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
  static const note = 'Note (optional)';
  static const noteHint = 'Add details or next steps';
  static const save = 'Save visit';
  static const saving = 'Saving…';
  static const saveFailed = 'Couldn’t save this visit. Try again.';
  static const offline = 'Visits are saved on this device, even offline.';
  static String lastSaved(String shop) => 'Last saved on this device · $shop';
}
