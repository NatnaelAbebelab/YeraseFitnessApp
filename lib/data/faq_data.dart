// lib/data/faq_data.dart
import 'package:yerase/presentation/widgets/faq_item.dart'; // Assuming faq_item.dart is in a 'models' folder one level up

// Your list of FAQs
// It's good practice to make this a 'final' list if it's not going to be modified at runtime
// after initialization.
final List<FAQItem> faqList = [
  FAQItem(
    question: 'I’m just a beginner, how can I start fitness and what kind of workout is best for me?',
    answer: 'Welcome! For beginners, we recommend starting with our "Foundation Fitness" course. It focuses on basic movements, proper form, and gradually building strength and endurance. You can find it in the "Courses" section. Listen to your body, stay consistent, and don\'t hesitate to consult with our mentors if you have specific concerns.',
  ),
  FAQItem(
    question: 'How do I track my progress in the app?',
    answer: 'You can track your progress in the "Progress" tab. Log your workouts, weight, measurements, and see your improvements over time with our visual charts and summaries.',
  ),
  FAQItem(
    question: 'Can I customize my meal plan if I have dietary restrictions?',
    answer: 'Yes, our meal plans offer flexibility. While we provide suggestions, you can often swap ingredients or meals based on your dietary preferences (e.g., vegetarian, gluten-free) and restrictions. Check the notes within each meal plan for customization options or use the filter features.',
  ),
  FAQItem(
    question: 'What if I miss a workout day?',
    answer: 'Don\'t worry if you miss a day! Consistency is key, but life happens. You can either pick up where you left off, or if your plan allows, slightly adjust your schedule. Some plans might offer rest days that you can shuffle. The most important thing is to get back on track with your next scheduled workout.',
  ),
  FAQItem(
    question: 'How often are new workouts or courses added?',
    answer: 'We strive to keep our content fresh and engaging! New workouts, challenges, and courses are added regularly, typically on a monthly basis. Keep an eye on the "New Releases" section or enable notifications to stay updated.',
  ),
  FAQItem(
    question: 'Is there a community or support group associated with the app?',
    answer: 'Absolutely! We have a community forum accessible from the "Community" tab where you can connect with other users, share your progress, ask questions, and motivate each other. Our mentors also participate in discussions there.',
  ),
  // Add more relevant FAQItems here
];
