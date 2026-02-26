# Feature Specification: Back

## Overview

The "Back" feature allows users to navigate to the previous page within the current browsing tab. It interacts with the WKWebView to manage the navigation history and provides a seamless way for users to return to previously visited pages.

## Feature Requirements

1. When the Menu Item "Back" is selected from the Swipe Menu, the WKWebView should navigate to the previous page in its history, if available.
2. If there is no previous page in the WKWebView's history, the "Back" action should be disabled to provide appropriate feedback to the user.
3. When the back action is triggered, the back button should indicate that the action was successful, by showing a brief animation of the icon and providing haptic feedback, to enhance the user experience. The icon animation should be a simple scale effect that briefly enlarges the icon before returning it to its original size, giving a visual cue that the back action has been initiated. The haptic feedback should be a light impact, providing a tactile response to the user's interaction.
4. The transition between pages when navigating back should be smooth and visually appealing, using appropriate animations to enhance the user experience.

## Testing Requirements

1. A XCUITest should be implemented to verify that the "Back" feature functions correctly. The test should:
   - Open a new tab and navigate to a specific URL.
   - Navigate to a second URL within the same tab.
   - Use the "Back" feature to return to the first URL.
   - Verify that the WKWebView displays the correct page after navigating back.
   - Verify that the back button is disabled when there are no previous pages in the history.