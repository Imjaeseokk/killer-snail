# Room loads generated database implementations by name and invokes their
# no-argument constructor through reflection. Keep the WorkManager database
# implementation required during AndroidX Startup, before Flutter starts.
-keep class androidx.work.impl.WorkDatabase_Impl { public <init>(); }
