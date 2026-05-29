import json
import os

def generate_floor_3_metadata():
   
    output_dir = "ivan_tower_f3_metadata"
    os.makedirs(output_dir, exist_ok=True)
    
    
    floor_number = 3
    sector_name = "DeFi & Finance Hub"
    description_text = "A state-of-the-art corporate environment situated on the 3rd Floor of Ivan Tower, operating as the core economic engine of the Genesis Island ecosystem. This space is optimized for decentralized trading floors, institutional vaults, and premier digital banking headquarters within the DeFi sector."
    image_ipfs = "ipfs://bafkreieccmalnnf5t5brgea2stobxld4lia5rftsp5axwcz5smlzygzwxa"

    
    for unit in range(1, 102):
        
        token_id = (floor_number * 1000) + unit
        
       
        if unit == 101:
            unit_type = "Penthouse"
            length = 60  
            width = 60
        else:
            unit_type = "Standard"
            length = 30
            width = 30

        
        metadata = {
            "name": f"Ivan Tower - F3-U{unit}",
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
    generate_floor_3_metadata()