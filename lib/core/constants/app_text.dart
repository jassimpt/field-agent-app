abstract final class AppText {
  static const title = 'Field visits';
  static const logVisit = 'Log a visit';
  static const shop = 'Shop name';
  static const shopHint = 'Enter shop name';
  static const missingShop = 'Enter a shop name';
  static const outcome = 'Visit outcome';
  static const missingOutcome = 'Select an outcome';
  static const order = 'Order placed';
  static const followUp = 'Follow-up needed';
  static const noOrder = 'No order';
  static const closed = 'Shop closed';
  static const photo = 'Shop front photo';
  static const camera = 'Camera';
  static const gallery = 'Gallery';
  static const remove = 'Remove photo';
  static const missingPhoto = 'Add a shop front photo';
  static const photoFailed =
      'Couldn’t load the photo. Try another image or source.';
  static const denied = 'Photo access denied. Check permissions in Settings.';
  static const noCamera =
      'Camera unavailable. Choose a photo from the gallery.';
  static const unavailable = 'Photo unavailable';
  static const note = 'Note (optional)';
  static const noteHint = 'Add details or next steps';
  static const save = 'Save visit';
  static const saving = 'Saving…';
  static const saveFailed = 'Couldn’t save this visit. Try again.';
  static const offline = 'Visits are saved on this device, even offline.';
  static const today = 'Today’s visits';
  static const emptyTitle = 'No visits yet';
  static const emptyHint = 'Log your first shop visit to see it here.';
  static const synced = 'Synced';
  static const pending = 'Saved on device · Pending sync';
  static const retrying = 'Saved on device · Will retry';
  static const syncing = 'Syncing…';
  static const retry = 'Retry now';
  static String remaining(int count) =>
      count == 1 ? '1 visit left to sync' : '$count visits left to sync';
  static String count(int total) => total == 1 ? '1 visit' : '$total visits';
}
