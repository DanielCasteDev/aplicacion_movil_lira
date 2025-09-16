#include <flutter_linux/flutter_linux.h>
#include <gtk/gtk.h>

#include "flutter/generated_plugin_registrant.h"
#include "my_application.h"

int main(int argc, char** argv) {
  g_autoptr(MyApplication) app = my_application_new();
  gtk_window_set_title(GTK_WINDOW(app), "LIRA - Aprendizaje Interactivo");
  gtk_window_set_default_size(GTK_WINDOW(app), 1280, 720);
  gtk_window_set_resizable(GTK_WINDOW(app), TRUE);
  
  return g_application_run(G_APPLICATION(app), argc, argv);
}
