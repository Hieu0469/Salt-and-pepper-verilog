import cv2
import matplotlib.pyplot as plt





# Example usage
img_path = r"E:\work\HDL\lab2\Lab2\baitap1_nhieu.jpg"  # Replace with your image file path
# img_path = r"output_image.png"
output_txt_path = "output_gray.txt"  # Replace with your desired output text file path
img = cv2.imread(img_path, cv2.IMREAD_GRAYSCALE)
print(img)
plt.imshow(img, cmap='gray')
# plt.axis('off')    
# plt.show()
with open(output_txt_path, 'w') as f:
    # Loop through each pixel
    for y in range(img.shape[0]):
        for x in range(img.shape[1]):
            # Get the grayscale value of the pixel at (x, y)
            gray_value = img[y, x]
            # Write in format: row,col:Gray
            f.write(f"{gray_value:02x} ")
        f.write("\n")  # New line after each row