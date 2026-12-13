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
    val fixCompileSdk37: Project.() -> Unit = {
        extensions
            .findByType(com.android.build.api.dsl.LibraryExtension::class.java)
            ?.let { androidExt ->
                if (androidExt.compileSdk == 37 && androidExt.compileSdkMinor == null) {
                    androidExt.compileSdkMinor = 0
                }
            }
    }
    if (project.state.executed) {
        fixCompileSdk37()
    } else {
        afterEvaluate { fixCompileSdk37() }
    }
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
