import "package:al_quran_v3/src/features/mushaf/data/datasources/indopak_mushaf_datasource.dart";
import "package:al_quran_v3/src/features/mushaf/domain/models/image_mushaf_config.dart";
import "package:al_quran_v3/src/features/mushaf/presentation/cubit/image_mushaf_cubit.dart";
import "package:injectable/injectable.dart";

@lazySingleton
class IndoPakMushafCubit extends ImageMushafCubit {
  IndoPakMushafCubit({
    required IndoPakMushafDataSource dataSource,
    super.backgroundDownloadService,
  }) : super(config: ImageMushafConfig.indoPak13Line, dataSource: dataSource);
}
