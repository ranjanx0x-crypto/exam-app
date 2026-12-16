# WorkManager (pulled in by Google Mobile Ads / Firebase) creates its Room database
# by reflection; R8 removed the generated constructor and the app crashed on start
# ("Failed to create an instance of androidx.work.impl.WorkDatabase").
-keep class * extends androidx.room.RoomDatabase { <init>(); }
-keep class androidx.work.impl.WorkDatabase_Impl { *; }
-keep class androidx.work.impl.** { *; }
