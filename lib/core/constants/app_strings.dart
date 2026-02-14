/// App-wide string constants
class AppStrings {
  AppStrings._();

  // App Info
  static const String appName = 'SkinGlow';
  static const String appTagline = 'Your gentle companion for radiant skin';
  
  // Navigation
  static const String navHome = 'Home';
  static const String navProducts = 'Products';
  static const String navTracker = 'Tracker';
  static const String navProfile = 'Profile';
  
  // Dashboard
  static const String goodMorning = 'Good morning';
  static const String goodAfternoon = 'Good afternoon';
  static const String goodEvening = 'Good evening';
  static const String currentStreak = 'Current Streak';
  static const String todayRoutine = 'Today\'s Routine';
  static const String morningRoutine = 'Morning Routine';
  static const String nightRoutine = 'Night Routine';
  static const String notStarted = 'Not Started';
  static const String inProgress = 'In Progress';
  static const String completed = 'Completed';
  
  // Routine
  static const String startRoutine = 'Start Routine';
  static const String completeRoutine = 'Complete Routine';
  static const String routineCompleted = 'Routine Completed!';
  static const String addProduct = 'Add Product';
  static const String noProducts = 'No products added yet';
  
  // Products
  static const String productLibrary = 'Product Library';
  static const String searchProducts = 'Search products...';
  static const String filterByCategory = 'Filter by Category';
  static const String allCategories = 'All Categories';
  static const String addNewProduct = 'Add New Product';
  static const String editProduct = 'Edit Product';
  static const String productName = 'Product Name';
  static const String brandName = 'Brand Name';
  static const String category = 'Category';
  static const String ingredients = 'Ingredients';
  static const String skinConcerns = 'Skin Concerns';
  static const String usageFrequency = 'Usage Frequency';
  static const String notes = 'Notes';
  static const String saveProduct = 'Save Product';
  static const String deleteProduct = 'Delete Product';
  
  // Categories
  static const String catCleanser = 'Cleanser';
  static const String catToner = 'Toner';
  static const String catSerum = 'Serum';
  static const String catMoisturizer = 'Moisturizer';
  static const String catSunscreen = 'Sunscreen';
  static const String catMask = 'Mask';
  static const String catExfoliant = 'Exfoliant';
  static const String catActive = 'Active';
  static const String catTreatment = 'Treatment';
  
  static const List<String> categories = [
    catCleanser,
    catToner,
    catSerum,
    catMoisturizer,
    catSunscreen,
    catMask,
    catExfoliant,
    catActive,
    catTreatment,
  ];
  
  // Skin Concerns
  static const String concernAcne = 'Acne';
  static const String concernAcneBlemishes = 'Acne & Blemishes';
  static const String concernAging = 'Aging';
  static const String concernDarkSpots = 'Dark Spots';
  static const String concernDryness = 'Dryness';
  static const String concernHydration = 'Hydration';
  static const String concernOiliness = 'Oiliness';
  static const String concernSensitivity = 'Sensitivity';
  static const String concernRedness = 'Redness';
  static const String concernPores = 'Large Pores';
  static const String concernDullness = 'Dullness';
  static const String concernTexture = 'Uneven Texture';
  static const String concernTanPigmentation = 'Tan & Pigmentation';
  static const String concernNormalSkin = 'Normal Skin';
  
  static const List<String> skinConcernsList = [
    concernAcne,
    concernAcneBlemishes,
    concernAging,
    concernDarkSpots,
    concernDryness,
    concernHydration,
    concernOiliness,
    concernSensitivity,
    concernRedness,
    concernPores,
    concernDullness,
    concernTexture,
    concernTanPigmentation,
    concernNormalSkin,
  ];
  
  // Skin Types
  static const String skinTypeOily = 'Oily';
  static const String skinTypeDry = 'Dry';
  static const String skinTypeCombination = 'Combination';
  static const String skinTypeSensitive = 'Sensitive';
  static const String skinTypeNormal = 'Normal';
  
  static const List<String> skinTypes = [
    skinTypeOily,
    skinTypeDry,
    skinTypeCombination,
    skinTypeSensitive,
    skinTypeNormal,
  ];
  
  // Tracker
  static const String skinTracker = 'Skin Tracker';
  static const String addLog = 'Add Log';
  static const String newLog = 'New Skin Log';
  static const String selectMood = 'How\'s your skin mood?';
  static const String selectConditions = 'Select skin conditions';
  static const String rateYourSkin = 'Rate your skin';
  static const String addPhoto = 'Add Photo';
  static const String takePhoto = 'Take Photo';
  static const String chooseFromGallery = 'Choose from Gallery';
  static const String viewPhoto = 'View Photo';
  static const String comparePhotos = 'Compare Photos';
  
  // Skin Conditions
  static const String conditionClear = 'Clear';
  static const String conditionAcne = 'Acne';
  static const String conditionDry = 'Dry';
  static const String conditionOily = 'Oily';
  static const String conditionSensitive = 'Sensitive';
  static const String conditionRed = 'Redness';
  static const String conditionGlow = 'Glowing';
  static const String conditionTexture = 'Textured';
  
  static const List<String> skinConditions = [
    conditionClear,
    conditionAcne,
    conditionDry,
    conditionOily,
    conditionSensitive,
    conditionRed,
    conditionGlow,
    conditionTexture,
  ];
  
  // Moods
  static const String moodHappy = 'Happy';
  static const String moodNeutral = 'Neutral';
  static const String moodSad = 'Sad';
  
  // Analytics
  static const String analytics = 'Analytics';
  static const String insights = 'Insights';
  static const String routineConsistency = 'Routine Consistency';
  static const String productUsage = 'Product Usage';
  static const String skinTrends = 'Skin Trends';
  static const String noDataYet = 'No data yet';
  static const String keepTracking = 'Keep tracking to see insights';
  
  // Profile & Settings
  static const String profile = 'Profile';
  static const String achievements = 'Achievements';
  static const String settings = 'Settings';
  static const String editProfile = 'Edit Profile';
  static const String yourName = 'Your Name';
  static const String skinType = 'Skin Type';
  static const String primaryConcerns = 'Primary Concerns';
  static const String customizeAvatar = 'Customize Avatar';
  static const String notifications = 'Notifications';
  static const String reminderTime = 'Reminder Time';
  static const String theme = 'Theme';
  static const String exportData = 'Export Data';
  static const String about = 'About';
  static const String privacyPolicy = 'Privacy Policy';
  
  // Achievements
  static const String achFirstRoutine = 'First Steps';
  static const String achFirstRoutineDesc = 'Complete your first routine';
  static const String achWeekStreak = 'Week Warrior';
  static const String achWeekStreakDesc = 'Maintain a 7-day streak';
  static const String achMonthStreak = 'Month Master';
  static const String achMonthStreakDesc = 'Maintain a 30-day streak';
  static const String achProductCollector = 'Product Explorer';
  static const String achProductCollectorDesc = 'Add 10 products to your library';
  static const String achSkinLogger = 'Dedicated Tracker';
  static const String achSkinLoggerDesc = 'Log your skin 10 times';
  
  // Affirmations
  static const List<String> affirmations = [
    'Your skin is blooming! 🌸',
    'Glowing from within! ✨',
    'Consistency is key! 💪',
    'You\'re taking great care of yourself! 💕',
    'Small steps, big results! 🌟',
    'Your skin thanks you! 😊',
    'Keep up the amazing work! 🎉',
    'Radiance is your natural state! ☀️',
  ];
  
  // Usage Frequency
  static const String freqDaily = 'Daily';
  static const String freqEveryOtherDay = 'Every Other Day';
  static const String freqTwiceWeekly = 'Twice Weekly';
  static const String freqWeekly = 'Weekly';
  static const String freqAsNeeded = 'As Needed';
  
  static const List<String> usageFrequencies = [
    freqDaily,
    freqEveryOtherDay,
    freqTwiceWeekly,
    freqWeekly,
    freqAsNeeded,
  ];
  
  // Validation Messages
  static const String requiredField = 'This field is required';
  static const String invalidInput = 'Please enter a valid value';
  
  // Actions
  static const String save = 'Save';
  static const String cancel = 'Cancel';
  static const String delete = 'Delete';
  static const String edit = 'Edit';
  static const String confirm = 'Confirm';
  static const String skip = 'Skip';
  static const String next = 'Next';
  static const String back = 'Back';
  static const String done = 'Done';
  
  // Privacy
  static const String privacyStatement = 
    'SkinGlow does not collect, transmit, or share any of your personal data. '
    'Everything stays on your device, encrypted and secure.';
  
  static const String cameraPermission = 
    'Camera access is needed to take progress photos for skin tracking.';
  
  static const String storagePermission = 
    'Storage access is needed to save and view your skin progress photos.';
}