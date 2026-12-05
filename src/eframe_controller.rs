use std::sync::Arc;
use std::sync::atomic::{AtomicBool, Ordering};

use eframe::egui::{self, Color32, RichText};

pub struct PopupApp {
    pub image_texture: egui::TextureHandle,
    pub exit_requested: Arc<AtomicBool>,
}

impl eframe::App for PopupApp {
    fn ui(&mut self, ui: &mut egui::Ui, _frame: &mut eframe::Frame) {
        egui::CentralPanel::default().show(ui, |ui| {
            ui.label(
                RichText::new("NDILI NDI CHI FWANDUUUMMMMMMM CHACHIKULU")
                    .color(Color32::RED)
                    .size(40.0)
                    .strong(),
            );
            ui.add(egui::Image::from_texture(&self.image_texture).max_size(ui.available_size()));
            if ui.button("close").clicked() {
                ui.ctx().send_viewport_cmd(egui::ViewportCommand::Close);
            }
            if ui.button("Exit").clicked() {
                self.exit_requested.store(true, Ordering::Relaxed);
                ui.ctx().send_viewport_cmd(egui::ViewportCommand::Close);
            }
        });
    }
}
