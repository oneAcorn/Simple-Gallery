pluginManagement {
    repositories {
        // 阿里云镜像（Android 插件 + 公共库 + Gradle 插件门户）
        maven("https://maven.aliyun.com/repository/google")
        maven("https://maven.aliyun.com/repository/public")
        maven("https://maven.aliyun.com/repository/gradle-plugin")
        // 腾讯云镜像（阿里云缺包时的第二选择）
        maven("https://mirrors.cloud.tencent.com/nexus/repository/maven-public/")
        maven("https://mirrors.cloud.tencent.com/nexus/repository/gradle-plugin/")

        // 官方仓库兜底
        gradlePluginPortal()
        google()
//        maven { url = uri("https://jitpack.io") }
//        jcenter()
        mavenCentral()
        maven(url = "https://artifactory.img.ly/artifactory/imgly")
    }
}
dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        // 阿里云镜像
        maven("https://maven.aliyun.com/repository/google")
        maven("https://maven.aliyun.com/repository/public")
        // 腾讯云镜像
        maven("https://mirrors.cloud.tencent.com/nexus/repository/maven-public/")
        val jitpack = maven("https://jitpack.io")
        // 镜像可能只有 POM，Gradle 会从提供 POM 的仓库下载同一模块的 AAR。
        exclusiveContent {
            forRepositories(jitpack)
            filter { includeGroup("com.github.tibbi") }
        }

        // 官方仓库兜底
        google()
//        maven { url = uri("https://jitpack.io") }
//        jcenter()
        mavenCentral()
        maven(url = "https://artifactory.img.ly/artifactory/imgly")
        maven(url = "https://maven.scijava.org/content/repositories/public")
    }
}

rootProject.name = "Simple-Gallery"
enableFeaturePreview("TYPESAFE_PROJECT_ACCESSORS")
include(":app")

val localCommons = file(".local/Simple-Commons")
if (localCommons.resolve("settings.gradle.kts").isFile) {
    includeBuild(localCommons) {
        dependencySubstitution {
            substitute(module("com.github.SimpleMobileTools:Simple-Commons")).using(project(":commons"))
        }
    }
}
