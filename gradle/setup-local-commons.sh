#!/bin/sh
set -eu

cd "$(dirname "$0")/.."

destination=.local/Simple-Commons
if [ -e "$destination" ]; then
    printf '%s\n' "$destination already exists. Move it aside before replacing it." >&2
    exit 1
fi

mkdir -p .local
staging=$(mktemp -d .local/commons.XXXXXXXX)
trap 'rm -rf "$staging"' EXIT
mkdir "$staging/commons" "$staging/rtl-viewpager"

catalog=gradle/libs.versions.toml
commons_revision=$(sed -n 's/^simple-commons = "\([^"]*\)"$/\1/p' "$catalog")
agp_version=$(sed -n 's/^gradlePlugins-agp = "\([^"]*\)"$/\1/p' "$catalog")
test -n "$commons_revision"
test -n "$agp_version"

curl -fsSL "https://codeload.github.com/SimpleMobileTools/Simple-Commons/tar.gz/$commons_revision" -o "$staging/commons.tar.gz"
tar -xzf "$staging/commons.tar.gz" --strip-components=1 -C "$staging/commons"

commons_catalog="$staging/commons/gradle/libs.versions.toml"
rtl_revision=$(sed -n 's/^rtlViewpager = "\([^"]*\)"$/\1/p' "$commons_catalog")
test -n "$rtl_revision"

curl -fsSL "https://codeload.github.com/duolingo/rtl-viewpager/tar.gz/$rtl_revision" -o "$staging/rtl-viewpager.tar.gz"
tar -xzf "$staging/rtl-viewpager.tar.gz" --strip-components=1 -C "$staging/rtl-viewpager"

# Composite Android builds must use the same Android Gradle plugin version.
sed "s/^gradlePlugins-agp = .*/gradlePlugins-agp = \"$agp_version\"/" "$commons_catalog" > "$staging/catalog.toml"
mv "$staging/catalog.toml" "$commons_catalog"

# Build the pinned RTL ViewPager Java sources with Commons.
commons_module="$staging/commons/commons"
mkdir -p "$commons_module/src/main/java"
cp -R "$staging/rtl-viewpager/src/main/java/com" "$commons_module/src/main/java/"
cp "$staging/rtl-viewpager/LICENSE" "$commons_module/LICENSE-rtl-viewpager"
sed 's@api(libs.rtl.viewpager)@api("androidx.viewpager:viewpager:1.0.0")@' "$commons_module/build.gradle.kts" > "$staging/commons.gradle.kts"
mv "$staging/commons.gradle.kts" "$commons_module/build.gradle.kts"

if [ -f local.properties ]; then
    cp local.properties "$staging/commons/local.properties"
fi

mv "$staging/commons" "$destination"
