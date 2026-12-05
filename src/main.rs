#![windows_subsystem = "windows"]

mod eframe_controller;

use eframe::egui::{self, Color32, RichText};
use std::sync::{
    Arc,
    atomic::{AtomicBool, Ordering},
};

fn main() -> Result<(), eframe::Error> {
    loop {
        let exit_requested = Arc::new(AtomicBool::new(false));
        let exit_requested_by_app = Arc::clone(&exit_requested);

        let options = eframe::NativeOptions {
            viewport: egui::ViewportBuilder::default()
                .with_inner_size([1000.0, 1000.0])
                .with_title("NDINE FWANDUUUUUM"),
            ..Default::default()
        };

        eframe::run_native(
            "FWANDUUUUUM",
            options,
            Box::new(move |cc| {
                let decoded_image =
                    image::load_from_memory(include_bytes!("image1.png"))?.thumbnail(2048, 2048);
                let rgba_image = decoded_image.to_rgba8();
                let image = egui::ColorImage::from_rgba_unmultiplied(
                    [rgba_image.width() as usize, rgba_image.height() as usize],
                    rgba_image.as_raw(),
                );
                let image_texture =
                    cc.egui_ctx
                        .load_texture("image1", image, egui::TextureOptions::LINEAR);

                Ok(Box::new(eframe_controller::PopupApp {
                    image_texture,
                    exit_requested: exit_requested_by_app,
                }))
            }),
        )?;

        if exit_requested.load(Ordering::Relaxed) {
            return Ok(());
        }
    }
}
