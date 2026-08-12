allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)

    // Use AGP 8+ Variant API finalizeDsl to set compileSdk to 34 safely after DSL parsing
    plugins.withId("com.android.library") {
        val androidComponents = project.extensions.findByName("androidComponents") as? com.android.build.api.variant.LibraryAndroidComponentsExtension
        androidComponents?.finalizeDsl { extension ->
            extension.compileSdk = 36

            // Override plugin-declared compileOptions (e.g. Java 8 from third-party plugins)
            extension.compileOptions.sourceCompatibility = JavaVersion.VERSION_17
            extension.compileOptions.targetCompatibility = JavaVersion.VERSION_17
        }
    }

    // Force JavaCompile tasks to 17
    tasks.withType<JavaCompile>().configureEach {
        sourceCompatibility = "17"
        targetCompatibility = "17"
    }

    // Force KotlinCompile tasks to 17
    tasks.withType<org.jetbrains.kotlin.gradle.tasks.KotlinCompile>().configureEach {
        compilerOptions {
            jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17)
        }
    }
}

subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
