# Feature Specification: Swipe Menu

## Overview

The Swipe Menu feature allows users to access a menu by swiping from the edge of the screen. This provides a convenient way to navigate through the app without needing to tap on a specific button.

## Feature Requirements

1. The Swipe Menu should be accessible by swiping from the left edge of the screen.
2. The main content should shift to the right when the Swipe Menu is opened. Visually, the main content should be above the menu on the z-axis, casting a shadow to indicate depth.
3. The Swipe Menu should contain navigation options such as "New Tab", "Add to Bookmarks", "Back", and "Settings".
4. The vertical position of the menu items should be determined by the vertical position of the user's finger. The "Back" menu item should be positioned at the positioned where the finger initiated the swipe, while the other menu items should be positioned above and below the "Back" menu item, with appropriate spacing between them. The horizantal position of the menu items should be fixed, aligned to the left edge of the screen, and should not move horizontally as the user swipes.
5. Menu items are triggered when the user lifts their finger while hovering over the menu item. The menu item should be highlighted when hovered over to provide visual feedback to the user. Also a Haptic feedback should be provided when hovering over a menu item to enhance the user experience and provide tactile feedback.
6. Menu items should be clearly visible, with appropriate spacing.
7. The Swipe Menu should be dismissible by swiping back to the left or lifting the finger while not on a menu item.
8. When a menu item is triggered, the menu items should remain at their current vertical position (not jump or reset). The vertical position should only be recalculated when a new swipe gesture begins.