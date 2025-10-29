Plant Reminder App

Overview

Plant Reminder is a simple iOS application designed to help users remember to water and care for their plants. It allows creating reminders with specific schedules, light levels, and water amounts, sending notifications at the exact time chosen by the user.

Platform: iOS (SwiftUI)
Language: Swift
Notifications: Local (UserNotifications)


Features
	•	Add plant reminders with:
	•	Name, room, light level, watering schedule, and water amount
	•	Local notifications scheduled from the moment of saving
	•	Foreground notifications with banner and sound
	•	Edit or delete reminders with automatic rescheduling
	•	Progress view showing how many plants are watered today
	•	Quick “Every 10 seconds (test)” schedule for development testing


How It Works
	•	Users create or edit plants through ReminderView.
	•	Notifications are handled by NotificationManager using repeating time-interval triggers.
	•	PlantStore manages plant data and user progress.
	•	NotificationDelegate displays banners and sounds while the app is open.


Project Structure
	•	PlantReminderApp.swift – Initializes app and requests notification permissions.
	•	NotificationManager.swift – Handles scheduling, canceling, and managing notifications.
	•	PlantStore.swift – Manages plant models and scheduling logic.
	•	ReminderView.swift – UI for creating or editing reminders.
	•	MainPlantsView.swift – Displays all plants and tracks progress.


Requirements
	•	iOS 15 or later
	•	Xcode 15 or later


Usage
	1.	Launch the app and allow notifications.
	2.	Tap + to add a new plant and set its schedule.
	3.	Receive notifications based on the selected frequency.
	4.	Edit or delete reminders anytime.


Future Enhancements
	•	Add a time picker and weekday selection.
	•	Enable interactive notifications (e.g., “Mark as watered”).
	•	Add persistent storage (Core Data or SwiftData).


Privacy

All data and notifications are stored locally on the device.
No information is shared or collected externally.


Why This README Matters

This README was created to:
	•	Communicate the purpose and functionality of the project clearly.
	•	Demonstrate professional documentation and awareness of best practices.
	•	Make the project easily discoverable and understandable.
	•	Enhance portfolio presentation and build credibility.
