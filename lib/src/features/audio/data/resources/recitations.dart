import 'package:al_quran_v3/src/features/audio/data/models/recitation_info_model.dart';
import 'package:al_quran_v3/src/features/audio/data/resources/continuous_audio_config.dart';

String baseOfSegmentsAudioResource =
    "audio/audio_with_segments_compressed/ayah-recitation";

List<Map<String, dynamic>> recitationsInfoList = [
  {
    "link": "https://verses.quran.foundation/Alafasy/mp3",
    "name": "Mishari Rashid Alafasy",
    "style": "Murattal",
    "segments_url":
        "$baseOfSegmentsAudioResource-mishari-rashid-al-afasy-murattal-hafs-953.json.txt",
    "continuous_slug": "mishari_rashid_alafasy_murattal",
    "continuous_audio_url": ContinuousAudioConfig.reciterAudioBaseUrl(
      "mishari_rashid_alafasy_murattal",
    ),
    "surah_segments_url": ContinuousAudioConfig.surahSegmentsUrl(
      "mishari_rashid_alafasy_murattal",
    ),
    "surahs_meta_url": ContinuousAudioConfig.surahsMetaUrl(
      "mishari_rashid_alafasy_murattal",
    ),

    "img":
        "https://www.assabile.com/media/person/200x256/mishary-rashid-alafasy.png",
    "bio":
        "https://www.assabile.com/mishary-rashid-alafasy-1/mishary-rashid-alafasy.htm",
    "source": "Quran.com",
  },
  {
    "link": "https://everyayah.com/data/Abdul_Basit_Murattal_64kbps",
    "name": "Abdul Basit Abdus Samad",
    "style": "Murattal",
    "segments_url":
        "$baseOfSegmentsAudioResource-abdul-basit-abdul-samad-murattal-hafs-950.json.txt",
    "continuous_slug": "abdul_basit_abdus_samad_murattal",
    "continuous_audio_url": ContinuousAudioConfig.reciterAudioBaseUrl(
      "abdul_basit_abdus_samad_murattal",
    ),
    "surah_segments_url": ContinuousAudioConfig.surahSegmentsUrl(
      "abdul_basit_abdus_samad_murattal",
    ),
    "surahs_meta_url": ContinuousAudioConfig.surahsMetaUrl(
      "abdul_basit_abdus_samad_murattal",
    ),
    "img":
        "https://www.assabile.com/media/person/200x256/abdelbasset-abdessamad.png",
    "bio":
        "https://www.assabile.com/abdelbasset-abdessamad-2/abdelbasset-abdessamad.htm",
    "source": "EveryAyah.com",
  },
  {
    "link": "https://verses.quran.foundation/AbdulBaset/Mujawwad/mp3",
    "name": "Abdul Basit Abdus Samad",
    "style": "Mujawwad",
    "segments_url":
        "$baseOfSegmentsAudioResource-abdul-basit-abdul-samad-mujawwad-hafs-949.json.txt",
    "img":
        "https://www.assabile.com/media/person/200x256/abdelbasset-abdessamad.png",
    "bio":
        "https://www.assabile.com/abdelbasset-abdessamad-2/abdelbasset-abdessamad.htm",
    "source": "Quran.com",
  },
  {
    "link": "https://everyayah.com/data/warsh/warsh_Abdul_Basit_128kbps",
    "name": "Abdul Basit Abdus Samad",
    "style": "Warsh",
    "img":
        "https://www.assabile.com/media/person/200x256/abdelbasset-abdessamad.png",
    "bio":
        "https://www.assabile.com/abdelbasset-abdessamad-2/abdelbasset-abdessamad.htm",
    "source": "EveryAyah.com",
  },

  {
    "link": "https://everyayah.com/data/Abdullah_Basfar_64kbps",
    "name": "Abdullah Basfar",
    "style": "Mujawwad",
    "img":
        "https://www.assabile.com/media/person/200x256/abdullah-ibn-ali-basfar.png",
    "bio":
        "https://www.assabile.com/abdullah-ibn-ali-basfar-6/abdullah-ibn-ali-basfar.htm",
    "source": "EveryAyah.com",
  },

  {
    "link": "https://everyayah.com/data/Abdurrahmaan_As-Sudais_64kbps",
    "name": "Abdur-Rahman as-Sudais",
    "style": "Murattal",
    "segments_url":
        "$baseOfSegmentsAudioResource-abdul-rahman-al-sudais-murattal-hafs-951.json.txt",
    "continuous_slug": "abdur_rahman_as_sudais_murattal",
    "continuous_audio_url": ContinuousAudioConfig.reciterAudioBaseUrl(
      "abdur_rahman_as_sudais_murattal",
    ),
    "surah_segments_url": ContinuousAudioConfig.surahSegmentsUrl(
      "abdur_rahman_as_sudais_murattal",
    ),
    "surahs_meta_url": ContinuousAudioConfig.surahsMetaUrl(
      "abdur_rahman_as_sudais_murattal",
    ),

    "img":
        "https://www.assabile.com/media/person/200x256/abdul-rahman-al-sudais.png",
    "bio":
        "https://www.assabile.com/abdul-rahman-al-sudais-12/abdul-rahman-al-sudais.htm",
    "source": "EveryAyah.com",
  },

  {
    "link": "https://everyayah.com/data/Abu_Bakr_Ash-Shaatree_64kbps",
    "name": "Abu Bakr al-Shatri",
    "style": "Murattal",
    "segments_url":
        "$baseOfSegmentsAudioResource-abu-bakr-al-shatri-murattal-hafs-952.json.txt",
    "img":
        "https://www.assabile.com/media/person/200x256/abu-bakr-al-shatri.png",
    "bio":
        "https://www.assabile.com/abu-bakr-al-shatri-34/abu-bakr-al-shatri.htm",
    "source": "EveryAyah.com",
  },

  {
    "link": "https://everyayah.com/data/ahmed_ibn_ali_al_ajamy_128kbps",
    "name": "Ahmed ibn Ali al-Ajamy",
    "style": "Murattal",
    "img": "https://www.assabile.com/media/person/200x256/ahmed-al-ajmi.png",
    "bio": "https://www.assabile.com/ahmed-al-ajmi-13/ahmed-al-ajmi.htm",
    "source": "EveryAyah.com",
  },

  {
    "link": "https://everyayah.com/data/Ghamadi_40kbps",
    "name": "Saad Al-Ghamdi",
    "segments_url":
        "$baseOfSegmentsAudioResource-saad-al-ghamdi-murattal-hafs-954.json.txt",
    "continuous_slug": "saad_al_ghamdi_murattal",
    "continuous_audio_url": ContinuousAudioConfig.reciterAudioBaseUrl(
      "saad_al_ghamdi_murattal",
    ),
    "surah_segments_url": ContinuousAudioConfig.surahSegmentsUrl(
      "saad_al_ghamdi_murattal",
    ),
    "surahs_meta_url": ContinuousAudioConfig.surahsMetaUrl(
      "saad_al_ghamdi_murattal",
    ),
    "style": "Murattal",
    "img": "https://www.assabile.com/media/person/200x256/saad-el-ghamidi.png",
    "bio": "https://www.assabile.com/saad-el-ghamidi-4/saad-el-ghamidi.htm",
    "source": "EveryAyah.com",
  },

  {
    "link": "https://everyayah.com/data/Hani_Rifai_64kbps",
    "name": "Hani ar-Rifai",
    "style": "Murattal",
    "segments_url":
        "$baseOfSegmentsAudioResource-hani-ar-rifai-recitation-murattal-hafs-68.json.txt",
    "img": "https://www.assabile.com/media/person/200x256/hani-ar-rifai.png",
    "bio": "https://www.assabile.com/hani-ar-rifai-86/hani-ar-rifai.htm",
    "source": "EveryAyah.com",
  },

  {
    "link": "https://everyayah.com/data/Husary_Mujawwad_64kbps",
    "name": "Mahmoud Khalil Al-Husary",
    "style": "Mujawwad",
    "segments_url":
        "$baseOfSegmentsAudioResource-mahmoud-khalil-al-husary-mujawwad-hafs-956.json.txt",
    "img":
        "https://www.assabile.com/media/person/200x256/mahmoud-khalil-al-hussary.png",
    "bio":
        "https://www.assabile.com/mahmoud-khalil-al-hussary-27/mahmoud-khalil-al-hussary.htm",
    "source": "EveryAyah.com",
  },
  {
    "link": "https://mirrors.quranicaudio.com/everyayah/Husary_64kbps",
    "name": "Mahmoud Khalil Al-Husary",
    "style": "Murattal",
    "segments_url":
        "$baseOfSegmentsAudioResource-mahmoud-khalil-al-husary-murattal-hafs-957.json.txt",

    "img":
        "https://www.assabile.com/media/person/200x256/mahmoud-khalil-al-hussary.png",
    "bio":
        "https://www.assabile.com/mahmoud-khalil-al-hussary-27/mahmoud-khalil-al-hussary.htm",
    "source": "Quran.com",
  },

  {
    "link": "https://everyayah.com/data/Hudhaify_64kbps",
    "name": "Ali Al-Hudhaify",
    "style": "Murattal",
    "img": "https://upload.wikimedia.org/wikipedia/commons/d/d7/Huthaify.jpg",
    "bio": "https://en.wikipedia.org/wiki/Ali_ibn_Abdur-Rahman_al_Hudhaify",
    "source": "EveryAyah.com",
  },

  {
    "link": "https://everyayah.com/data/Ibrahim_Akhdar_32kbps",
    "name": "Ibrahim Akhdar",
    "style": "Murattal",
    "img":
        "https://www.assabile.com/media/person/200x256/ibrahim-al-akhdar.png",
    "bio":
        "https://www.assabile.com/ibrahim-al-akhdar-16/ibrahim-al-akhdar.htm",
    "source": "EveryAyah.com",
  },

  {
    "link": "https://everyayah.com/data/Maher_AlMuaiqly_64kbps",
    "name": "Maher Al Muaiqly",
    "style": "Murattal",
    "segments_url":
        "$baseOfSegmentsAudioResource-maher-al-mu-aiqly-murattal-hafs-948.json.txt",
    "continuous_slug": "maher_al_muaiqly_murattal",
    "continuous_audio_url": ContinuousAudioConfig.reciterAudioBaseUrl(
      "maher_al_muaiqly_murattal",
    ),
    "surah_segments_url": ContinuousAudioConfig.surahSegmentsUrl(
      "maher_al_muaiqly_murattal",
    ),
    "surahs_meta_url": ContinuousAudioConfig.surahsMetaUrl(
      "maher_al_muaiqly_murattal",
    ),
    "img": "https://www.assabile.com/media/person/200x256/maher-al-mueaqly.png",
    "bio": "https://www.assabile.com/maher-al-mueaqly-33/maher-al-mueaqly.htm",
    "source": "EveryAyah.com",
  },

  {
    "link": "https://everyayah.com/data/Minshawy_Murattal_128kbps",
    "name": "Mohamed Siddiq al-Minshawi",
    "segments_url":
        "$baseOfSegmentsAudioResource-muhammad-siddiq-al-minshawi-murattal-hafs-959.json.txt",
    "style": "Murattal",
    "img":
        "https://www.assabile.com/media/person/200x256/mohamed-seddik-el-menchaoui.png",
    "bio":
        "https://www.assabile.com/mohamed-siddiq-el-minshawi-3/mohamed-siddiq-el-minshawi.htm",
    "source": "EveryAyah.com",
  },
  {
    "link": "https://verses.quran.foundation/Minshawi/Mujawwad/mp3",
    "name": "Mohamed Siddiq al-Minshawi",
    "style": "Mujawwad",
    "img":
        "https://www.assabile.com/media/person/200x256/mohamed-seddik-el-menchaoui.png",
    "bio":
        "https://www.assabile.com/mohamed-siddiq-el-minshawi-3/mohamed-siddiq-el-minshawi.htm",
    "source": "Quran.com",
  },

  {
    "link": "https://everyayah.com/data/Muhammad_Ayyoub_64kbps",
    "name": "Muhammad Ayyoub",
    "style": "Murattal",
    "img": "https://upload.wikimedia.org/wikipedia/en/4/40/Muhammad_Ayyub.jpeg",
    "bio": "https://en.wikipedia.org/wiki/Muhammad_Ayyub",
    "source": "EveryAyah.com",
  },

  {
    "link": "https://everyayah.com/data/Muhammad_Jibreel_64kbps",
    "name": "Muhammad Jibreel",
    "style": "Murattal",
    "img": "https://www.assabile.com/media/person/200x256/muhammad-jebril.png",
    "bio": "https://www.assabile.com/muhammad-jibreel-59/muhammad-jibreel.htm",
    "source": "EveryAyah.com",
  },

  {
    "link": "https://everyayah.com/data/Mustafa_Ismail_48kbps",
    "name": "Mustafa Ismail",
    "style": "Mujawwad",
    "img": "https://www.assabile.com/media/person/200x256/mustapha-ismail.png",
    "bio": "https://www.assabile.com/mustafa-ismail-48/mustafa-ismail.htm",
    "source": "EveryAyah.com",
  },

  {
    "link": "https://everyayah.com/data/Saood_ash-Shuraym_64kbps",
    "name": "Sa'ud ash-Shuraym",
    "segments_url":
        "$baseOfSegmentsAudioResource-saud-al-shuraim-murattal-hafs-960.json.txt",
    "style": "Murattal",
    "img": "https://www.assabile.com/media/person/200x256/saoud-shuraim.png",
    "bio": "https://www.assabile.com/saud-shuraim-11/saud-shuraim.htm",
    "source": "EveryAyah.com",
  },

  {
    "link": "https://everyayah.com/data/Salaah_AbdulRahman_Bukhatir_128kbps",
    "name": "Salah Bukhatir",
    "style": "Murattal",
    "img": "https://www.assabile.com/media/person/200x256/salah-bukhatir.png",
    "bio": "https://www.assabile.com/salah-bukhatir-23/salah-bukhatir.htm",
    "source": "EveryAyah.com",
  },

  {
    "link": "https://everyayah.com/data/Muhsin_Al_Qasim_192kbps",
    "name": "Muhsin Al Qasim",
    "style": "Murattal",
    "img":
        "https://www.assabile.com/media/person/200x256/abdulmohsen-al-qasim.png",
    "bio":
        "https://www.assabile.com/abdulmohsen-al-qasim-45/abdulmohsen-al-qasim.htm",
    "source": "EveryAyah.com",
  },

  {
    "link": "https://everyayah.com/data/Abdullaah_3awwaad_Al-Juhaynee_128kbps",
    "name": "Abdullah Awad Al-Juhani",
    "style": "Murattal",
    "img":
        "https://www.assabile.com/media/person/200x256/abdullah-awad-al-juhani.png",
    "bio":
        "https://www.assabile.com/abdullah-awad-al-juhani-93/abdullah-awad-al-juhani.htm",
    "source": "EveryAyah.com",
  },

  {
    "link": "https://everyayah.com/data/Salah_Al_Budair_128kbps",
    "name": "Salah Al Budair",
    "style": "Murattal",
    "img": "https://www.assabile.com/media/person/200x256/salah-al-budair.png",
    "bio": "https://www.assabile.com/salah-al-budair-17/salah-al-budair.htm",
    "source": "EveryAyah.com",
  },

  {
    "link": "https://everyayah.com/data/Abdullah_Matroud_128kbps",
    "name": "Abdullah Matroud",
    "style": "Murattal",
    "img":
        "https://upload.wikimedia.org/wikipedia/commons/4/41/Abdullah_Al_Matroud.jpg",
    "bio": "https://en.wikipedia.org/wiki/Abdullah_Matroud",
    "source": "EveryAyah.com",
  },

  {
    "link": "https://everyayah.com/data/Ahmed_Neana_128kbps",
    "name": "Ahmed Nuaina",
    "style": "Murattal",
    "img": "https://www.assabile.com/media/person/200x256/ahmed-nuinaa.png",
    "bio": "https://www.assabile.com/ahmed-nuinaa-75/ahmed-nuinaa.htm",
    "source": "EveryAyah.com",
  },

  {
    "link": "https://everyayah.com/data/Muhammad_AbdulKareem_128kbps",
    "name": "Muhammad AbdulKareem",
    "style": "Murattal",
    "img":
        "https://www.assabile.com/media/person/200x256/muhammad-abdulkareem.png",
    "bio":
        "https://www.assabile.com/muhammad-abdulkareem-50/muhammad-abdulkareem.htm",
    "source": "EveryAyah.com",
  },

  {
    "link": "https://everyayah.com/data/khalefa_al_tunaiji_64kbps",
    "name": "Khalifa Al-Tunaiji",
    "style": "Murattal",
    "segments_url":
        "$baseOfSegmentsAudioResource-khalifa-al-tunaiji-murattal-hafs-958.json.txt",
    "img":
        "https://www.assabile.com/media/person/200x256/khalifa-al-tunaiji.png",
    "bio":
        "https://www.assabile.com/khalifa-al-tunaiji-73/khalifa-al-tunaiji.htm",
    "source": "EveryAyah.com",
  },

  {
    "link": "https://everyayah.com/data/mahmoud_ali_al_banna_32kbps",
    "name": "Mahmoud Ali Al-Banna",
    "style": "Mujawwad",
    "img":
        "https://www.assabile.com/media/person/200x256/mahmud-ali-al-banna.png",
    "bio":
        "https://www.assabile.com/mahmoud-ali-al-banna-25/mahmoud-ali-al-banna.htm",
    "source": "EveryAyah.com",
  },

  {
    "link": "https://everyayah.com/data/warsh/warsh_ibrahim_aldosary_128kbps",
    "name": "Ibrahim Al-Dosary",
    "style": "Warsh",
    "img":
        "https://way2quran.com/_next/image?url=https%3A%2F%2Fstorage.googleapis.com%2Fway2quran_storage%2Fimgs%2Fibrahim-al-dosari.png&w=640&q=75",
    "bio":
        "https://www.assabile.com/ibrahim-al-dossari-206/ibrahim-al-dossari.htm",
    "source": "EveryAyah.com",
  },

  {
    "link": "https://everyayah.com/data/warsh/warsh_yassin_al_jazaery_64kbps",
    "name": "Yassin Al-Jazaery",
    "style": "Warsh",
    "img": "https://www.assabile.com/media/person/200x256/al-qari-yassen.png",
    "bio":
        "https://www.assabile.com/yassen-al-jazairi-37/yassen-al-jazairi.htm",
    "source": "EveryAyah.com",
  },

  {
    "link": "https://everyayah.com/data/Khaalid_Abdullaah_al-Qahtaanee_192kbps",
    "name": "Khalid Abdullah al-Qahtani",
    "style": "Murattal",
    "img":
        "https://www.assabile.com/media/person/200x256/khaled-al-qahtani.png",
    "bio":
        "https://www.assabile.com/khaled-al-qahtani-46/khaled-al-qahtani.htm",
    "source": "EveryAyah.com",
  },

  {
    "link": "https://everyayah.com/data/Yasser_Ad-Dussary_128kbps",
    "name": "Yasser Ad-Dussary",
    "segments_url":
        "$baseOfSegmentsAudioResource-yasser-al-dosari-murattal-hafs-961.json.txt",
    "continuous_slug": "yasser_ad_dussary_murattal",
    "continuous_audio_url": ContinuousAudioConfig.reciterAudioBaseUrl(
      "yasser_ad_dussary_murattal",
    ),
    "surah_segments_url": ContinuousAudioConfig.surahSegmentsUrl(
      "yasser_ad_dussary_murattal",
    ),
    "surahs_meta_url": ContinuousAudioConfig.surahsMetaUrl(
      "yasser_ad_dussary_murattal",
    ),
    "style": "Murattal",
    "img":
        "https://www.assabile.com/media/person/200x256/yasser-al-dossari.png",
    "bio": "https://www.assabile.com/yasser-al-dosari-52/yasser-al-dosari.htm",
    "source": "EveryAyah.com",
  },

  {
    "link": "https://everyayah.com/data/Nasser_Alqatami_128kbps",
    "name": "Nasser Al Qatami",
    "style": "Murattal",
    "img": "https://www.assabile.com/media/person/200x256/nasser-al-qatami.png",
    "bio": "https://www.assabile.com/nasser-al-qatami-61/nasser-al-qatami.htm",
    "source": "EveryAyah.com",
  },

  {
    "link": "https://everyayah.com/data/Sahl_Yassin_128kbps",
    "name": "Sahl Yassin",
    "style": "Murattal",
    "img": "https://www.assabile.com/media/person/200x256/sahl-yassin.png",
    "bio": "https://www.assabile.com/sahl-yasin-20/sahl-yasin.htm",
    "source": "EveryAyah.com",
  },

  {
    "link": "https://everyayah.com/data/aziz_alili_128kbps",
    "name": "Aziz Alili",
    "style": "Murattal",
    "img": "https://www.assabile.com/media/person/200x256/aziz-alili.jpg",
    "bio": "https://www.assabile.com/aziz-alili-507/aziz-alili.htm",
    "source": "EveryAyah.com",
  },

  {
    "link": "https://everyayah.com/data/Yaser_Salamah_128kbps",
    "name": "Yaser Salamah",
    "style": "Murattal",
    "img": "https://www.assabile.com/media/person/200x256/yasser-salama.jpg",
    "bio": "https://www.assabile.com/yasser-salama-314/yasser-salama.htm",
    "source": "EveryAyah.com",
  },

  {
    "link": "https://everyayah.com/data/Akram_AlAlaqimy_128kbps",
    "name": "Akram Al Alaqimy",
    "style": "Murattal",
    "img": "https://www.assabile.com/media/person/200x256/akram-al-aalakmi.png",
    "bio": "https://www.assabile.com/akram-al-aalakmi-80/akram-al-aalakmi.htm",
    "source": "EveryAyah.com",
  },

  {
    "link": "https://everyayah.com/data/Ali_Jaber_64kbps",
    "name": "Ali Jaber",
    "style": "Murattal",
    "img": "https://www.assabile.com/media/person/200x256/ali-jaber.png",
    "bio": "https://www.assabile.com/ali-jaber-28/ali-jaber.htm",
    "source": "EveryAyah.com",
  },

  {
    "link": "https://everyayah.com/data/Fares_Abbad_64kbps",
    "name": "Fares Abbad",
    "style": "Murattal",
    "img": "https://www.assabile.com/media/person/200x256/fares-abbad.png",
    "bio": "https://www.assabile.com/fares-abbad-18/fares-abbad.htm",
    "source": "EveryAyah.com",
  },

  {
    "link": "https://everyayah.com/data/Ayman_Sowaid_64kbps",
    "name": "Ayman Sowaid",
    "style": "Murattal",
    "img": "https://www.assabile.com/media/person/200x256/ayman-swid.jpg",
    "bio": "https://www.assabile.com/ayman-swed-345/ayman-swed.htm",
    "source": "EveryAyah.com",
  },

  {
    "link":
        "https://mirrors.quranicaudio.com/everyayah/Mohammad_al_Tablaway_128kbps",
    "name": "Mohamed al-Tablawi",
    "segments_url":
        "$baseOfSegmentsAudioResource-mohamed-al-tablawi-recitation-murattal-hafs-73.json.txt",
    "style": "Mujawwad",
    "img": "https://www.assabile.com/media/person/200x256/mohamed-tablawi.png",
    "bio": "https://www.assabile.com/mohamed-tablawi-31/mohamed-tablawi.htm",
    "source": "Quran.com",
  },
];

final List<ReciterInfoModel> availableRecitations = recitationsInfoList
    .map((e) => ReciterInfoModel.fromMap(e))
    .toList();

final List<ReciterInfoModel> continuousRecitations = availableRecitations
    .where((r) => r.supportsContinuous)
    .toList();
