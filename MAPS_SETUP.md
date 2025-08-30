# Google Maps Configuration for Android

## Steps to configure Google Maps API for Android:

### 1. Get Google Maps API Key
1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create a new project or select existing project
3. Enable the following APIs:
   - Maps SDK for Android
   - Maps SDK for iOS  
   - Places API
   - Directions API
   - Geocoding API

### 2. Create API Key
1. Go to "Credentials" in the API & Services section
2. Click "Create Credentials" > "API Key"
3. Copy the API key
4. Restrict the API key to specific APIs for security

### 3. Configure Android
1. Open `android/app/src/main/AndroidManifest.xml`
2. Add the following inside the `<application>` tag:

```xml
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_GOOGLE_MAPS_API_KEY_HERE" />
```

### 4. Configure iOS
1. Open `ios/Runner/Info.plist`
2. Add the following before the closing `</dict>` tag:

```xml
<key>io.flutter.embedded_views_preview</key>
<true/>
<key>NSLocationWhenInUseUsageDescription</key>
<string>This app needs location access to show your current location on the map and for delivery services.</string>
<key>NSLocationAlwaysAndWhenInUseUsageDescription</key>
<string>This app needs location access to show your current location on the map and for delivery services.</string>
```

### 5. Configure Web
1. Open `web/index.html`
2. Add the following script tag in the `<head>` section:

```html
<script src="https://maps.googleapis.com/maps/api/js?key=YOUR_GOOGLE_MAPS_API_KEY_HERE&libraries=places"></script>
```

### 6. Update AppConstants
Replace the placeholders in `lib/constants/app_constants.dart`:
- Update `supabaseUrl` with your actual Supabase project URL
- Update `supabaseAnonKey` with your actual Supabase anon key

### 7. Location Permissions
The app will automatically request location permissions when needed.
Make sure to test on a physical device for best results.

### 8. Testing
- Test on both Android and iOS devices
- Verify that maps load correctly
- Test location services
- Test address search functionality

## Important Notes:
- Keep your API keys secure
- Set up proper API key restrictions in Google Cloud Console
- Monitor API usage to avoid unexpected charges
- Test thoroughly before deployment