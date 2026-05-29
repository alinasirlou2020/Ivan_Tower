import json
import os

def generate_floor_2_metadata():
    
    output_dir = "ivan_tower_f2_metadata"
    os.makedirs(output_dir, exist_ok=True)
    
    
    floor_number = 2
    sector_name = "Digital Art & Entertainment"
    description_text = "A premium architectural space located on the 2nd Floor of Ivan Tower, serving as the cultural heart of the Genesis Island ecosystem. This unit is custom-tailored for digital galleries, immersive virtual experiences, and Web3 creators to showcase next-generation digital art and entertainment."
    image_ipfs = "ipfs://bafkreibkkpkqoekcy32o3wrw2hnb3zmyaydb2lul45dgmylmjph23brwei"

    
    for unit in range(1, 102):
        
        token_id = (floor_number * 1000) + unit
        
        
        if unit == 101:
            unit_type = "Penthouse"
            length = 50  
            width = 70
        else:
            unit_type = "Standard"
            length = 25
            width = 35

        
        metadata = {
            "name": f"Ivan Tower - F2-U{unit}",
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
    generate_floor_2_metadata()