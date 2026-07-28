const backendVersion = 'v1';
const baseUrl = 'https://dev.yerasefitness.com/api/$backendVersion';
const domain = 'https://dev.yerasefitness.com';

const loginUrl = '$baseUrl/users/account/sign-in/';
const signupUrl = '$baseUrl/users/account/create/';
const resetUrl = '$baseUrl/users/account/reset-password/';
const updateUserUrl = '$baseUrl/users/account/update-account/';
const activateUrl = '$baseUrl/users/account/activate/';
const resendOTPCodeUrl = '$baseUrl/users/account/resend-otp-code/';
const changePasswordUrl = '$baseUrl/users/account/change-password/';
const profilePicUrl = '$domain/media/users/profile/';
const refreshUrl = '$baseUrl/users/token/refresh';
const logoutUrl = '$baseUrl/users/account/log-out/'; //.replace(queryParameters: {'refresh': token});

const getCourseUrl = '$baseUrl/users/courses/get-courses/';
const getCourseCategoryUrl = '$baseUrl/users/courses/get-course-categories/';
const getCourseDetailUrl = '$baseUrl/users/courses/get-course/'; //.replace(queryParameters: {'id': id});
const getCourseThumbnailUrl = '$domain/media/course/thumbnail/';
const getLessonThumbnailUrl = '$domain/media/course/lesson/';

const getShopItemsCategories = '$baseUrl/users/shop/get-items-categories/';
const getShopItem = '$baseUrl/users/shop/get-items/';
const getShopItemDetails = '$baseUrl/users/shop/get-item/'; //.replace(queryParameters: {'id': id});
const getItemCategoryImage = '$domain/media/item/category/';
const getItemImage = '$domain/media/item/item-thumbnail/';
const getItemVariationImage = '$domain/media/item/ecommerce-variation/';
const addToCart = '$baseUrl/users/shop/add-to-cart/';
const addToWishlist = '$baseUrl/users/shop/add-to-wishlist/'; //.replace(queryParameters: {'id': id});
const removeFromWishlist = '$baseUrl/users/shop/delete-wishlist-item/'; //.replace(queryParameters: {'id': id});
const submitReviewUrl = '$baseUrl/users/shop/add-item-review/';
const getWishlists = '$baseUrl/users/shop/get-wishlist-items/';
const getCartItemsUrl = '$baseUrl/users/shop/get-cart-items/';
const removeFromCart = '$baseUrl/users/shop/delete-cart-item/'; //.replace(queryParameters: {'id': id});'
const submitEcommercePaymentConfirmation = '$baseUrl/users/payment-confirmation/add-ecommerce-pc/';

const getAllMealPlan = '$baseUrl/users/meal-plans/get-meal-plans/';
const getMealPlan = '$baseUrl/users/meal-plans/get-meal-plan/'; //.replace(queryParameters: {'id': id});
const getMealPlanThumbnailUrl = '$domain/media/meal/plan/';
const getRecipeThumbnailUrl = '$domain/media/meal/recipe-thumbnail/';

const getAllAudioBook = '$baseUrl/users/audiobook/get-audio-books/';
const getAudiobook = '$baseUrl/users/audiobook/get-audio-book/'; //.replace(queryParameters: {'id': id});
const getAudiobookThumbnailUrl = '$domain/media/audiobook/thumbnail/';
const getAudiobookSlicedAudio = '$domain/media/audiobook/audiobook-sliced-audio/';
const getAudiobookFullAudio = '$domain/media/audiobook/audiobook-audio/';

const createPlaylists = '$baseUrl/users/audiobook/add-update-playlist/';
const addAudiosToPlaylist = '$baseUrl/users/audiobook/add-audio-playlist/';
const removeAudiosFromPlaylist = '$baseUrl/users/audiobook/remove-audio-playlist/'; //.replace(queryParameters: {'id': id, 'audio': audio});
const getAllPlaylists = '$baseUrl/users/audiobook/get-user-playlists/';
const getPlaylist = '$baseUrl/users/audiobook/get-user-playlist/'; //.replace(queryParameters: {'id': id});
const deletePlaylists = '$baseUrl/users/audiobook/delete-playlist/'; //.replace(queryParameters: {'id': id});

const getPackagePlans = '$baseUrl/users/package/get-package-plans/';
const getPackagePlan = '$baseUrl/users/package/get-package-plan/'; //.replace(queryParameters: {'id': id});

const paymentMethods = '$baseUrl/users/payment-confirmation/get-payment-methods/';
const subscribePackagePlan = '$baseUrl/users/payment-confirmation/add-package-pc/';
const getPaymentMethodIcon = '$domain/media/payment-method/icon/';

const getMe = '$baseUrl/users/account/get-me/'; // .replace(queryParameters: {'email': email});

const checkSubscription = '$baseUrl/users/subscription/check-subscription/'; // .replace(queryParameters: {'customer' : user id, 'package' : package id}
const getUserSubscription = '$baseUrl/users/subscription/get-user-subscription/'; // .replace(queryParameters: {'customer' : user id}
const upgradeSubscription = '$baseUrl/users/subscription/upgrade-subscription/';

const getSubscriptionPayments = '$baseUrl/users/payment-confirmation/get-user-package-pcs/'; // .replace(queryParameters: {'id': 25}
const getEcommercePayments = '$baseUrl/users/payment-confirmation/get-user-ecommerce-pcs/'; // .replace(queryParameters: {'id': 25}'

const calorieCalculatorUrl = '$baseUrl/users/calorie/calculate/';
const mealImageUrl = '$domain/media/meal/calorie/';

// TODO: Replace with actual todo API endpoints once available
const todoBaseUrl = '$baseUrl/users/todo/';
const getAllTodosUrl = '${todoBaseUrl}get-todos/';
const addTodoUrl = '${todoBaseUrl}add-todo/';
const updateTodoUrl = '${todoBaseUrl}update-todo/';
const deleteTodoUrl = '${todoBaseUrl}delete-todo/';

