#include "my_application.h"

#include <flutter_linux/flutter_linux.h>
#ifdef GDK_WINDOWING_X11
#include <gdk/gdkx.h>
#endif

#include "flutter/generated_plugin_registrant.h"

#ifdef HAVE_WOFF2DEC
#include <woff2/decode.h>
#include <algorithm>
#include <cstdio>
#include <fstream>
#include <string>
#include <vector>
#endif

static void woff2_method_call_cb(FlMethodChannel* channel,
                                   FlMethodCall* method_call,
                                   gpointer user_data) {
  g_autoptr(FlMethodResponse) response = nullptr;
  const gchar* method = fl_method_call_get_name(method_call);

  if (g_strcmp0(method, "convertWoff2File") == 0) {
#ifdef HAVE_WOFF2DEC
    FlValue* args = fl_method_call_get_args(method_call);
    if (args != nullptr && fl_value_get_type(args) == FL_VALUE_TYPE_MAP) {
      FlValue* in_val = fl_value_lookup_string(args, "inputPath");
      FlValue* out_val = fl_value_lookup_string(args, "outputPath");
      if (in_val != nullptr && out_val != nullptr &&
          fl_value_get_type(in_val) == FL_VALUE_TYPE_STRING &&
          fl_value_get_type(out_val) == FL_VALUE_TYPE_STRING) {
        const std::string input_path = fl_value_get_string(in_val);
        const std::string output_path = fl_value_get_string(out_val);
        std::ifstream ifs(input_path, std::ios::binary | std::ios::ate);
        if (ifs.is_open()) {
          const std::streamsize file_size = ifs.tellg();
          ifs.seekg(0, std::ios::beg);
          if (file_size > 0) {
            std::vector<uint8_t> input_bytes(static_cast<size_t>(file_size));
            if (ifs.read(reinterpret_cast<char*>(input_bytes.data()), file_size)) {
              std::string ttf_buffer;
              woff2::WOFF2StringOut out(&ttf_buffer);
              if (woff2::ConvertWOFF2ToTTF(input_bytes.data(), input_bytes.size(), &out) &&
                  out.Size() > 0) {
                const size_t write_len = std::min(out.Size(), ttf_buffer.size());
                const std::string tmp_path = output_path + ".tmp";
                std::ofstream ofs(tmp_path, std::ios::binary | std::ios::trunc);
                if (ofs.is_open()) {
                  ofs.write(ttf_buffer.data(), static_cast<std::streamsize>(write_len));
                  ofs.close();
                  if (ofs.good() && std::rename(tmp_path.c_str(), output_path.c_str()) == 0) {
                    response = FL_METHOD_RESPONSE(
                        fl_method_success_response_new(fl_value_new_bool(TRUE)));
                  } else {
                    std::remove(tmp_path.c_str());
                  }
                }
              }
            }
          }
        }
      }
    }
    if (response == nullptr) {
      response = FL_METHOD_RESPONSE(
          fl_method_success_response_new(fl_value_new_bool(FALSE)));
    }
#else
    response = FL_METHOD_RESPONSE(
        fl_method_success_response_new(fl_value_new_bool(FALSE)));
#endif
  } else {
    response = FL_METHOD_RESPONSE(fl_method_not_implemented_response_new());
  }

  fl_method_call_respond(method_call, response, nullptr);
}

struct _MyApplication {
  GtkApplication parent_instance;
  char** dart_entrypoint_arguments;
};

G_DEFINE_TYPE(MyApplication, my_application, GTK_TYPE_APPLICATION)

// Implements GApplication::activate.
static void my_application_activate(GApplication* application) {
  MyApplication* self = MY_APPLICATION(application);
  GtkWindow* window =
      GTK_WINDOW(gtk_application_window_new(GTK_APPLICATION(application)));

  // Use a header bar when running in GNOME as this is the common style used
  // by applications and is the setup most users will be using (e.g. Ubuntu
  // desktop).
  // If running on X and not using GNOME then just use a traditional title bar
  // in case the window manager does more exotic layout, e.g. tiling.
  // If running on Wayland assume the header bar will work (may need changing
  // if future cases occur).
  gboolean use_header_bar = TRUE;
#ifdef GDK_WINDOWING_X11
  GdkScreen* screen = gtk_window_get_screen(window);
  if (GDK_IS_X11_SCREEN(screen)) {
    const gchar* wm_name = gdk_x11_screen_get_window_manager_name(screen);
    if (g_strcmp0(wm_name, "GNOME Shell") != 0) {
      use_header_bar = FALSE;
    }
  }
#endif
  if (use_header_bar) {
    GtkHeaderBar* header_bar = GTK_HEADER_BAR(gtk_header_bar_new());
    gtk_widget_show(GTK_WIDGET(header_bar));
    gtk_header_bar_set_title(header_bar, "Al Quran Tafsir, Audio & Prayer");
    gtk_header_bar_set_show_close_button(header_bar, TRUE);
    gtk_window_set_titlebar(window, GTK_WIDGET(header_bar));
  } else {
    gtk_window_set_title(window, "Al Quran Tafsir, Audio & Prayer");
  }

  gtk_window_set_default_size(window, 1280, 720);
  gtk_widget_show(GTK_WIDGET(window));

  g_autoptr(FlDartProject) project = fl_dart_project_new();
  fl_dart_project_set_dart_entrypoint_arguments(project, self->dart_entrypoint_arguments);

  FlView* view = fl_view_new(project);
  gtk_widget_show(GTK_WIDGET(view));
  gtk_container_add(GTK_CONTAINER(window), GTK_WIDGET(view));

  fl_register_plugins(FL_PLUGIN_REGISTRY(view));

  g_autoptr(FlStandardMethodCodec) woff2_codec = fl_standard_method_codec_new();
  FlMethodChannel* woff2_channel = fl_method_channel_new(
      fl_engine_get_binary_messenger(fl_view_get_engine(view)),
      "al_quran/woff2",
      FL_METHOD_CODEC(woff2_codec));
  fl_method_channel_set_method_call_handler(woff2_channel, woff2_method_call_cb,
                                            nullptr, nullptr);
  g_object_set_data_full(G_OBJECT(view), "woff2_channel", woff2_channel,
                         g_object_unref);

  gtk_widget_grab_focus(GTK_WIDGET(view));
}

// Implements GApplication::local_command_line.
static gboolean my_application_local_command_line(GApplication* application, gchar*** arguments, int* exit_status) {
  MyApplication* self = MY_APPLICATION(application);
  // Strip out the first argument as it is the binary name.
  self->dart_entrypoint_arguments = g_strdupv(*arguments + 1);

  g_autoptr(GError) error = nullptr;
  if (!g_application_register(application, nullptr, &error)) {
     g_warning("Failed to register: %s", error->message);
     *exit_status = 1;
     return TRUE;
  }

  g_application_activate(application);
  *exit_status = 0;

  return TRUE;
}

// Implements GApplication::startup.
static void my_application_startup(GApplication* application) {
  //MyApplication* self = MY_APPLICATION(object);

  // Perform any actions required at application startup.

  G_APPLICATION_CLASS(my_application_parent_class)->startup(application);
}

// Implements GApplication::shutdown.
static void my_application_shutdown(GApplication* application) {
  //MyApplication* self = MY_APPLICATION(object);

  // Perform any actions required at application shutdown.

  G_APPLICATION_CLASS(my_application_parent_class)->shutdown(application);
}

// Implements GObject::dispose.
static void my_application_dispose(GObject* object) {
  MyApplication* self = MY_APPLICATION(object);
  g_clear_pointer(&self->dart_entrypoint_arguments, g_strfreev);
  G_OBJECT_CLASS(my_application_parent_class)->dispose(object);
}

static void my_application_class_init(MyApplicationClass* klass) {
  G_APPLICATION_CLASS(klass)->activate = my_application_activate;
  G_APPLICATION_CLASS(klass)->local_command_line = my_application_local_command_line;
  G_APPLICATION_CLASS(klass)->startup = my_application_startup;
  G_APPLICATION_CLASS(klass)->shutdown = my_application_shutdown;
  G_OBJECT_CLASS(klass)->dispose = my_application_dispose;
}

static void my_application_init(MyApplication* self) {}

MyApplication* my_application_new() {
  // Set the program name to the application ID, which helps various systems
  // like GTK and desktop environments map this running application to its
  // corresponding .desktop file. This ensures better integration by allowing
  // the application to be recognized beyond its binary name.
  g_set_prgname(APPLICATION_ID);

  return MY_APPLICATION(g_object_new(my_application_get_type(),
                                     "application-id", APPLICATION_ID,
                                     "flags", G_APPLICATION_NON_UNIQUE,
                                     nullptr));
}
