#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 3 ]]; then
  echo "Usage: $0 <target-dir> <app-name> <android-package>" >&2
  exit 1
fi

TARGET_DIR="$1"
APP_NAME="$2"
ANDROID_PACKAGE="$3"

if [[ "$ANDROID_PACKAGE" != *.* ]]; then
  echo "Android package must look like com.example.app" >&2
  exit 1
fi

if [[ -e "$TARGET_DIR" ]]; then
  echo "Target already exists: $TARGET_DIR" >&2
  exit 1
fi

SKILL_DIR="$(cd "$(dirname "$0")/.." && pwd)"
TARGET_DIR_ABS="$(mkdir -p "$(dirname "$TARGET_DIR")" && cd "$(dirname "$TARGET_DIR")" && pwd)/$(basename "$TARGET_DIR")"
PACKAGE_PATH="${ANDROID_PACKAGE//./\/}"
APP_SLUG="$(printf '%s' "$APP_NAME" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9]+/-/g; s/^-+|-+$//g')"

mkdir -p "$TARGET_DIR_ABS/app/src/main/java/$PACKAGE_PATH"
mkdir -p "$TARGET_DIR_ABS/app/src/main/res/layout"
mkdir -p "$TARGET_DIR_ABS/app/src/main/res/values"
mkdir -p "$TARGET_DIR_ABS/gradle/wrapper"
mkdir -p "$TARGET_DIR_ABS/.android-box64-bin"

cat > "$TARGET_DIR_ABS/settings.gradle" <<'GRADLE'
pluginManagement {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        google()
        mavenCentral()
    }
}

rootProject.name = 'S24BasicApp'
include ':app'
GRADLE

cat > "$TARGET_DIR_ABS/build.gradle" <<'GRADLE'
plugins {
    id 'com.android.application' version '8.8.2' apply false
    id 'org.jetbrains.kotlin.android' version '2.0.21' apply false
}
GRADLE

cat > "$TARGET_DIR_ABS/gradle.properties" <<GRADLE
org.gradle.jvmargs=-Xmx2048m -XX:MaxMetaspaceSize=512m -Dfile.encoding=UTF-8
android.useAndroidX=true
android.nonTransitiveRClass=true
kotlin.code.style=official
android.enableAapt2Daemon=false
android.aapt2FromMavenOverride=$TARGET_DIR_ABS/.android-box64-bin/aapt2
GRADLE

cat > "$TARGET_DIR_ABS/app/build.gradle" <<'GRADLE'
plugins {
    id 'com.android.application'
    id 'org.jetbrains.kotlin.android'
}

android {
    namespace '__ANDROID_PACKAGE__'
    compileSdk 35

    defaultConfig {
        applicationId '__ANDROID_PACKAGE__'
        minSdk 24
        targetSdk 35
        versionCode 1
        versionName '1.0'
    }

    buildTypes {
        release {
            minifyEnabled false
            proguardFiles getDefaultProguardFile('proguard-android-optimize.txt'), 'proguard-rules.pro'
        }
    }

    compileOptions {
        sourceCompatibility JavaVersion.VERSION_17
        targetCompatibility JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = '17'
    }
}

dependencies {
    implementation 'androidx.core:core-ktx:1.13.1'
    implementation 'androidx.appcompat:appcompat:1.7.0'
    implementation 'com.google.android.material:material:1.12.0'
}
GRADLE

sed -i "s/__ANDROID_PACKAGE__/$ANDROID_PACKAGE/g" "$TARGET_DIR_ABS/app/build.gradle"

cat > "$TARGET_DIR_ABS/app/proguard-rules.pro" <<'EOF_PRO'
# Keep defaults for this basic app.
EOF_PRO

cat > "$TARGET_DIR_ABS/app/src/main/AndroidManifest.xml" <<'XML'
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">

    <application
        android:allowBackup="true"
        android:label="@string/app_name"
        android:supportsRtl="true"
        android:theme="@style/Theme.S24BasicApp">
        <activity
            android:name=".MainActivity"
            android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>
    </application>

</manifest>
XML

cat > "$TARGET_DIR_ABS/app/src/main/java/$PACKAGE_PATH/MainActivity.kt" <<KOTLIN
package $ANDROID_PACKAGE

import android.os.Bundle
import androidx.appcompat.app.AppCompatActivity

class MainActivity : AppCompatActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContentView(R.layout.activity_main)
    }
}
KOTLIN

cat > "$TARGET_DIR_ABS/app/src/main/res/layout/activity_main.xml" <<'XML'
<?xml version="1.0" encoding="utf-8"?>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:gravity="center"
    android:orientation="vertical"
    android:padding="24dp">

    <TextView
        android:layout_width="wrap_content"
        android:layout_height="wrap_content"
        android:text="Hola S24"
        android:textAppearance="@style/TextAppearance.AppCompat.Large"
        android:textStyle="bold" />

    <TextView
        android:layout_width="wrap_content"
        android:layout_height="wrap_content"
        android:layout_marginTop="12dp"
        android:text="APK debug compilado desde Clawbot"
        android:textAppearance="@style/TextAppearance.AppCompat.Body1" />

</LinearLayout>
XML

cat > "$TARGET_DIR_ABS/app/src/main/res/values/themes.xml" <<'XML'
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <style name="Theme.S24BasicApp" parent="Theme.MaterialComponents.DayNight.NoActionBar" />
</resources>
XML

cat > "$TARGET_DIR_ABS/app/src/main/res/values/strings.xml" <<XML
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <string name="app_name">$APP_NAME</string>
</resources>
XML

cp "$SKILL_DIR/templates/gradlew" "$TARGET_DIR_ABS/gradlew"
chmod +x "$TARGET_DIR_ABS/gradlew"
cp "$SKILL_DIR/templates/gradlew.bat" "$TARGET_DIR_ABS/gradlew.bat"
cp "$SKILL_DIR/templates/gradle/wrapper/gradle-wrapper.jar" "$TARGET_DIR_ABS/gradle/wrapper/gradle-wrapper.jar"
cp "$SKILL_DIR/templates/gradle/wrapper/gradle-wrapper.properties" "$TARGET_DIR_ABS/gradle/wrapper/gradle-wrapper.properties"

cat > "$TARGET_DIR_ABS/.android-box64-bin/sdk-tool" <<EOF_TOOL
#!/usr/bin/env bash
set -euo pipefail

tool_name="\$(basename "\$0")"
exec "$SKILL_DIR/scripts/android-sdk-x64.sh" "\$tool_name" "\$@"
EOF_TOOL
chmod +x "$TARGET_DIR_ABS/.android-box64-bin/sdk-tool"
ln -sf sdk-tool "$TARGET_DIR_ABS/.android-box64-bin/aapt2"
ln -sf sdk-tool "$TARGET_DIR_ABS/.android-box64-bin/adb"
ln -sf sdk-tool "$TARGET_DIR_ABS/.android-box64-bin/apksigner"
ln -sf sdk-tool "$TARGET_DIR_ABS/.android-box64-bin/zipalign"

echo "Scaffold complete: $TARGET_DIR_ABS"
echo "Project slug: $APP_SLUG"
