# Feature Specification: New Tab

## Overview

The "New Tab" feature allows users to open a new browsing tab within the application. It triggers an address bar to appear as a semi-transparent overlay over the current content, enabling users to enter a URL or search query for the new tab. The current tab is implemented using a WKWebView. It has no visible UI elements other than the web content itself, so it covers the entire screen. 

## Feature Requirements

1. When the Menu Item "New Tab" is selected from the Swipe Menu, a semi-transparent (blurred background) overlay should appear over the current tab's content. This overlay should contain an address bar at the top where users can enter a URL or search query for the new tab.
2. The overlay should have a "Cancel" button on the left side of the address bar. Tapping this button should dismiss the overlay and return the user to the current tab without opening a new tab.
3. The address bar should be focused automatically when the overlay appears, bringing up the keyboard for user input.
4. The overlay should have a "Go" button on the right side of the address bar. Tapping this button should open a new tab with the URL or search query entered by the user.
5. If the user taps outside the address bar or on the "Cancel" button, the overlay should be dismissed without opening a new tab.
6. The transition of the overlay appearing and disappearing should be smooth and visually appealing, using appropriate animations to enhance the user experience.
7. The new tab is implemented using a WKWebView, which should load the URL or search query entered by the user when the "Go" button is tapped.
8. The WKWebView for the new tab covers the entire screen
9. The swipe menu should always be accessible from the new tab, allowing users to easily navigate to other features or open additional tabs.