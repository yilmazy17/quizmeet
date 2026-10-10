import 'package:cloud_functions/cloud_functions.dart';

/// Single source of truth for callable backend placement. Keeping the region
/// here prevents one repository silently falling back to `us-central1`.
class CloudFunctionsService {
  const CloudFunctionsService._();

  static const region = 'europe-west1';

  static FirebaseFunctions get instance =>
      FirebaseFunctions.instanceFor(region: region);
}
