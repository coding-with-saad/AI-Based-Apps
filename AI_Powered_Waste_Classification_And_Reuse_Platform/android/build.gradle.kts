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
}

subprojects {
    afterEvaluate {
        val extension = project.extensions.findByName("android")
        if (extension != null) {
            try {
                val method = extension.javaClass.getMethod("compileSdkVersion", Int::class.java)
                method.invoke(extension, 36)
            } catch (_: Exception) {}

            try {
                val compileOpt = extension.javaClass.getMethod("getCompileOptions").invoke(extension)
                compileOpt.javaClass.getMethod("setSourceCompatibility", JavaVersion::class.java).invoke(compileOpt, JavaVersion.VERSION_17)
                compileOpt.javaClass.getMethod("setTargetCompatibility", JavaVersion::class.java).invoke(compileOpt, JavaVersion.VERSION_17)
            } catch (_: Exception) {}
        }
    }

    configurations.all {
        exclude(group = "org.tensorflow", module = "tensorflow-lite-api")
        exclude(group = "org.tensorflow", module = "tensorflow-lite-gpu")
    }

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
