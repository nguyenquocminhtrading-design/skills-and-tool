"""
Template: Headless Blender Render Script (3D Product WebP Sequence)
Usage:
    blender -b -P template-render-script.py
"""

import bpy
import math
import os

def setup_scene():
    scene = bpy.context.scene
    scene.render.engine = 'CYCLES'
    
    # Dùng CPU fallback nếu không có GPU CUDA/OptiX
    preferences = bpy.context.preferences
    cycles_preferences = preferences.addons['cycles'].preferences
    cycles_preferences.compute_device_type = 'NONE'  # Hoặc 'CUDA'/'OPTIX' nếu có GPU
    scene.cycles.device = 'CPU'
    
    # Thiết lập Denoise
    scene.cycles.use_denoising = True
    scene.cycles.samples = 64  # Samples vừa đủ cho sản phẩm sạch mà nhanh
    
    # Thiết lập kích thước & WebP
    scene.render.resolution_x = 1080
    scene.render.resolution_y = 1080
    scene.render.image_settings.file_format = 'WEBP'
    scene.render.image_settings.quality = 90
    scene.render.image_settings.color_mode = 'RGBA'
    scene.render.film_transparent = True  # Nền trong suốt hoặc tùy chọn

    # Thiết lập Frame Range (60 frames)
    scene.frame_start = 1
    scene.frame_end = 60

def setup_studio_lighting():
    # Xóa đèn cũ
    bpy.ops.object.select_by_type(type='LIGHT')
    bpy.ops.object.delete()
    
    # Đèn Key Light
    bpy.ops.object.light_add(type='AREA', location=(2, -2, 3))
    key_light = bpy.context.active_object
    key_light.data.energy = 300
    key_light.data.size = 2.0
    
    # Đèn Fill Light (mềm mại, giảm gắt)
    bpy.ops.object.light_add(type='AREA', location=(-2, -1, 2))
    fill_light = bpy.context.active_object
    fill_light.data.energy = 120
    fill_light.data.size = 3.0
    
    # Đèn Rim Light (tạo viền khối tách sản phẩm khỏi nền)
    bpy.ops.object.light_add(type='SPOT', location=(0, 3, 2))
    rim_light = bpy.context.active_object
    rim_light.data.energy = 250

def animate_product(product_obj, layers=None):
    """
    Frame 1 - 30: Xoay 360 độ quanh trục Z
    Frame 31 - 60: Tách lớp (Exploded view)
    """
    # 1. Animation Xoay 360 độ
    product_obj.rotation_euler = (0, 0, 0)
    product_obj.keyframe_insert(data_path="rotation_euler", frame=1)
    
    product_obj.rotation_euler = (0, 0, math.radians(360))
    product_obj.keyframe_insert(data_path="rotation_euler", frame=30)
    
    # 2. Animation Tách lớp (nếu có các thành phần lớp)
    if layers:
        for idx, layer in enumerate(layers):
            # Vị trí gốc tại frame 30
            layer.keyframe_insert(data_path="location", frame=30)
            
            # Tách ra theo phương thẳng đứng hoặc ngang tại frame 60
            offset_z = (idx - len(layers) / 2) * 0.15
            layer.location.z += offset_z
            layer.keyframe_insert(data_path="location", frame=60)

def render_sequence(output_dir="public/frames/"):
    os.makedirs(output_dir, exist_ok=True)
    scene = bpy.context.scene
    scene.render.filepath = os.path.join(output_dir, "frame_###")
    bpy.ops.render.render(animation=True)
    print(f"✔ Đã render xong 60 frames WebP tại: {output_dir}")

if __name__ == "__main__":
    setup_scene()
    setup_studio_lighting()
    print("Sẵn sàng cho render pipeline.")
