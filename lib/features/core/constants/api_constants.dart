class ApiConstants {
  static const String baseUrl = 'https://tekko-api.yvagacore.com/api';
  //Version Prod -->  https://tekko-api.yvagacore.com/api
  static const String registerEndpoint = '/register';
  static const String loginEndpoint = '/login';
  static const String experienceEndpoint = '/experience';
  static const String updateExperienceEndpoint = '/updateExperience';
  static const String pinEndpoint = '/securityParent';
  static const String createActivityEndpoint = '/createActivity';
  static const String getActivityEndpoint = '/getAllActivity';
  static const String getActivityKidEndpoint = '/getActivityByKid';
  static const String updateActivity = '/updateActivityStatus';
  static const String getProfileDetails = '/getProfileDetails';
  static const String updateProfileDetails = '/updateProfile';
  static const String updatePinToken = '/updatePin';
  static const String stripePaymentIntent = '/donation';
  static const String createTasksEndpoint = '/createTask';
  static const String getTaskByKid = '/getTaskByKid';
  static const String updateTaskStatus = '/updateStatusTask';
  static const String createMapsDetails = '/createMaps';
  static const String getMapsDetails = '/getMapByParent';
  static const String updateMapsDetails = '/updateMaps';
  static const String recoverAccountEndpoint = '/recoverAccount';
  static const String sendPinByEmailEndpoint = '/senderPin';
  static const String deleteTaskByKid = '/deleteTaskByKid';
  static const String versionAppEndpoint = '/versionApp';
  static const String authGoogleEndpoint = '/authGoogle';
  static const String getBooksInfoEndpoint = '/books/list';
  static const String blockBookEndpoint = '/books/block';
  static const String deleteBlockEndpoint = '/books/deleteBlock';
  static const String getKidBooksEndpoint = '/books/listKid';
  static const String registerDeviceEndpoint = '/devices/register';
  static const String updateDevicePreferencesEndpoint = '/devices/preferences';
  static const String unregisterDeviceEndpoint = '/devices/unregister';
}
