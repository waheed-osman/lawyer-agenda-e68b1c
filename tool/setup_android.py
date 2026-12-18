import os

def fix_gradle():
    gradle_path = "android/build.gradle.kts"
    if not os.path.exists(gradle_path):
        return

    with open(gradle_path, "r") as f:
        content = f.read()

    # Intercept compileSdk and NDK side-by-side downloads to avoid sdkmanager error 1 on CI
    patch = """
allprojects {
    afterEvaluate { p ->
        if (p.hasProperty('android')) {
            def cur = p.android.compileSdk
            if (cur != null && cur < 36) {
                p.android.compileSdk = 36
            }
        }
    }
}
"""
    if patch not in content:
        with open(gradle_path, "a") as f:
            f.write(patch)

if __name__ == "__main__":
    fix_gradle()
