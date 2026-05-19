import cv2
import numpy as np
import matplotlib.pyplot as plt

img_width = 430
img_height = 554


output_txt_path = "img_out.txt"  # Replace with your desired output text file path
# Read the output text file
with open(output_txt_path, 'r') as f:
    lines = f.readlines()
# Convert the lines into a 2D list of pixel values
line_from_third = lines[3:]  # Skip the first two lines
pixel_values = []
for line in line_from_third:
    row_values = [int(value, 16) for value in line.split()]
    pixel_values.append(row_values)
pixel_array = np.array(pixel_values, dtype=np.uint8)
        # Kiểm tra xem số lượng pixel có khớp với kích thước (width * height) không
if len(pixel_array) != img_width * img_height:
    print(f"Cảnh báo: Số lượng pixel ({len(pixel_array)}) "
            f"không khớp với kích thước {img_width}x{img_height} ({img_width*img_height})")
    # Nếu dư hoặc thiếu, có thể cắt bớt hoặc điều chỉnh lại kích thước
    pixel_array = pixel_array[:img_width * img_height]

# 3. Reshape mảng 1D thành mảng 2D (height, width)
image = pixel_array.reshape((img_height, img_width))
cv2.imwrite("output_image.png", image)  # Lưu ảnh dưới dạng PNG



from skimage.metrics import peak_signal_noise_ratio as psnr
from skimage.metrics import structural_similarity as ssim
import cv2
import numpy as np
# image_true: ảnh gốc, image_test: ảnh sau khi lọc

image_true = cv2.imread("Lab2/baitap1_anhgoc.jpg", cv2.IMREAD_GRAYSCALE)
image_test = cv2.imread("output_image.png", cv2.IMREAD_GRAYSCALE)

psnr_val = psnr(image_true, image_test)
ssim_val = ssim(image_true, image_test)

print(f"PSNR: {psnr_val} dB")
print(f"SSIM: {ssim_val}")

# 4. Hiển thị ảnh bằng Matplotlib


original_image = cv2.imread("Lab2/baitap1_nhieu.jpg", cv2.IMREAD_GRAYSCALE)
plt.figure(figsize=(12, 6))
plt.subplot(1, 3, 1)
plt.imshow(original_image, cmap='gray', vmin=0, vmax=255)
plt.title("Ảnh nhiễu (baitap1_nhieu.jpg)")
plt.axis('off') # Ẩn trục tọa độ

ground_truth_image = cv2.imread("Lab2/baitap1_anhgoc.jpg", cv2.IMREAD_GRAYSCALE)
plt.subplot(1, 3, 2)
plt.imshow(ground_truth_image, cmap='gray', vmin=0, vmax=255)
plt.title("Ảnh gốc (baitap1_anhgoc.jpg)")
plt.axis('off') # Ẩn trục tọa độ


plt.subplot(1, 3, 3)
plt.imshow(image, cmap='gray', vmin=0, vmax=255)
plt.title(f"Ảnh sau khi lọc nhiễu ({img_width}x{img_height})")
plt.axis('off') # Ẩn trục tọa độ
plt.show()