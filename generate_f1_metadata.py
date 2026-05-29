import json
import os

def generate_floor_1_metadata():
    
    output_dir = "ivan_tower_f1_metadata"
    os.makedirs(output_dir, exist_ok=True)
    
    
    floor_number = 1
    sector_name = "Technology"
    description_text = "An exclusive architectural unit located on the 1st Floor of Ivan Tower, fully integrated into the technology and innovation sector of the Genesis Island ecosystem. Designed for next-generation decentralized utilities."
    image_ipfs = "ipfs://bafybeifmnsraa7sc5deh65j34kfoox2isnr4mgiobtgz5wgmz7azv426gy"

    
    for unit in range(1, 102):
        
        token_id = (floor_number * 1000) + unit
        
        
        if unit == 101:
            unit_type = "Penthouse"
            length = 40  
            width = 60
        else:
            unit_type = "Standard"
            length = 20
            width = 30

        
        metadata = {
            "name": f"Ivan Tower - F1-U{unit}",
            "description": description_text,
            "image": image_ipfs,
            "attributes": [
                {"trait_type": "Sector", "value": sector_name},
                {"trait_type": "Unit Type", "value": unit_type},
                {"trait_type": "Floor", "value": floor_number},
                {"trait_type": "Unit", "value": unit},
                {"trait_type": "Length", "value": length},
                {"trait_type": "Width", "value": width}
            ]
        }
        
        
        file_path = os.path.join(output_dir, f"{token_id}.json")
        with open(file_path, "w", encoding="utf-8") as f:
            json.dump(metadata, f, indent=4, ensure_ascii=False)

    print(f"✅ تعداد 101 فایل متادیتا (با پسوند .json) با موفقیت در پوشه '{output_dir}' ساخته شد.")

if __name__ == "__main__":
    generate_floor_1_metadata()