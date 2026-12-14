import "package:al_quran_v3/src/features/mushaf/data/datasources/madinah_mushaf_datasource.dart";
import "package:al_quran_v3/src/features/mushaf/domain/models/image_mushaf_config.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/cubit/image_mushaf_cubit.dart";
import "package:injectable/injectable.dart";

@lazySingleton
class MadinahMushafCubit extends ImageMushafCubit {
  MadinahMushafCubit({
    required MadinahMushafDataSource dataSource,
    super.backgroundDownloadService,
  }) : super(config: ImageMushafConfig.madinahColor, dataSource: dataSource);
}
