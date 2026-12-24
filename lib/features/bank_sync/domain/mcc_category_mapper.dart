/// Maps a card operation's MCC (merchant category code) to one of Lumina's
/// built-in categories. Unknown codes return `''` (uncategorised) rather
/// than a wrong guess: a wrong category is worse than none.
abstract final class MccCategoryMapper {
  static const food = 'cat_food';
  static const transport = 'cat_transport';
  static const shopping = 'cat_shopping';
  static const entertainment = 'cat_entertainment';
  static const housing = 'cat_housing';

  /// Money sent from card to card.
  static const personToPerson = 4829;

  /// ATM / cash withdrawals and cash-like operations: money moves to cash,
  /// it is not spent. Importing them as expenses would double-count once
  /// the cash itself is spent.
  static bool isCashWithdrawal(int mcc) => mcc == 6010 || mcc == 6011;

  static String categoryFor(int mcc) {
    if (_food.contains(mcc)) return food;
    if (_transport.contains(mcc) || (mcc >= 3000 && mcc <= 3299)) {
      return transport; // 3000–3299: airlines
    }
    if (_housing.contains(mcc)) return housing;
    if (_entertainment.contains(mcc) || (mcc >= 3501 && mcc <= 3999)) {
      return entertainment; // 3501–3999: hotels
    }
    if (_shopping.contains(mcc) ||
        (mcc >= 5300 && mcc <= 5399) ||
        (mcc >= 5600 && mcc <= 5699) ||
        (mcc >= 5940 && mcc <= 5999)) {
      return shopping;
    }
    return '';
  }

  static const _food = {
    5411, 5412, 5422, 5441, 5451, 5462, 5499, // groceries, bakeries
    5811, 5812, 5813, 5814, // catering, restaurants, bars, fast food
    5921, // beer / wine / liquor stores
  };

  static const _transport = {
    4011,
    4111,
    4112,
    4121,
    4131,
    4411,
    4457,
    4468,
    4511,
    4582,
    4784,
    4789,
    5172,
    5511,
    5521,
    5531,
    5532,
    5533,
    5541,
    5542,
    5552,
    5571,
    5599,
    7512,
    7513,
    7519,
    7523,
    7531,
    7534,
    7535,
    7538,
    7542,
    7549,
  };

  static const _housing = {
    4812, 4814, 4816, 4900, // phone, internet, utilities
    6513, // rent
    1520, 1711, 1731, 1740, 1750, 1761, 1771, // contractors
    5200, 5211, 5231, 5251, 5261, // home improvement, hardware, garden
    5712, 5713, 5714, 5718, 5719, 5722, // furniture, appliances
    7210, 7211, 7216, 7217, 7342, 7349, // laundry, cleaning
  };

  static const _entertainment = {
    4899, // streaming / cable
    5733, 5735, 5815, 5816, 5817, 5818, // music, digital goods, games
    7011, 7032, 7033, // hotels, camps
    7832, 7841, 7911, 7922, 7929, 7932, 7933, 7941, // cinema, shows
    7991, 7992, 7993, 7994, 7996, 7997, 7998, 7999, // recreation
  };

  static const _shopping = {
    5045, 5065, 5094, 5122, 5137, 5139, // electronics, wholesale goods
    5732, 5734, // electronics, software
    5912, // pharmacies
    5931, 5932, 5933, 5935, 5937, // second-hand, antiques
    7230, 7298, // beauty
  };
}
