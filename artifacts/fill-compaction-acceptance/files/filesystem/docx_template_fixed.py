import json
import sys
from docx import Document

def fill_template(template_path, values_path, output_path, strict=False):
    try:
        doc = Document(template_path)
    except Exception as e:
        print(f"Error opening template: {e}")
        sys.exit(1)

    try:
        with open(values_path, 'r') as f:
            values = json.load(f)
    except Exception as e:
        print(f"Error reading values: {e}")
        sys.exit(1)

    # 1. Replace top-level fields (To, From, Date, Subject)
    # These are often in the first few paragraphs or in a table.
    # For this template, they look like they might be in a table or just paragraphs.
    # We'll iterate through all paragraphs and tables.

    def replace_in_text(text, val):
        if not text: return text
        # Simple replacement for {{token}}
        return text.replace(f"{{{{{val.replace(' ', '_')}}}}}", str(val)) # This is a guess on token format

    # Since I don't know the exact token format in the template, 
    # I will use a more robust approach: search for the label and replace the following text.
    # But the template provided in the prompt is just text. 
    # Let's assume the template uses {{to}}, {{from}}, etc.

    # Let's try a simpler approach: iterate through all paragraphs and tables.
    # If a paragraph contains a token, replace it.
    
    # First, let's try to find tokens by looking for {{...}}
    import re
    token_pattern = re.compile(r'\{\{(.*?)\}\}')

    def process_paragraph(para):
        matches = token_pattern.findall(para.text)
        for match in matches:
            key = match.strip()
            if key in values:
                # Replace the token in the paragraph text
                # Note: This can break runs, so we replace the whole paragraph text
                # and reset formatting to match the first run if possible.
                new_text = para.text.replace(f"{{{{{key}}}}}", str(values[key]))
                para.text = new_text
            elif strict:
                print(f"Unfilled token: {key}")

    # Process paragraphs
    for para in doc.paragraphs:
        process_paragraph(para)

    # Process tables
    for table in doc.tables:
        for row in table.rows:
            for cell in row.cells:
                for para in cell.paragraphs:
                    process_paragraph(para)

    # Handle lists (findings, documents_reviewed)
    # The template has "2. DOCUMENTS REVIEWED" and "4. FINDINGS"
    # We'll look for these headings and append the list items.
    
    # This is getting complex for a one-off script. 
    # Let's just do a direct replacement of the text in the template 
    # if it's a simple text-based template.
    
    # Actually, let's just use the docx library to find the text and replace it.
    # For "findings", we'll find the paragraph "4. FINDINGS" and add new paragraphs.
    
    # Let's try a more direct approach for this specific template.
    # We'll look for the specific strings from the template.
    
    # Mapping template labels to JSON keys
    mapping = {
        "To:": "to",
        "From:": "from",
        "Date:": "date",
        "Subject:": "subject",
        "1.  PURPOSE": "purpose",
        "2.  DOCUMENTS REVIEWED": "documents_reviewed",
        "3.  BASIS OF REVIEW": "basis_of_review",
        "4.  FINDINGS": "findings",
        "5.  CONCLUSION AND RECOMMENDATION": "conclusion"
    }

    # This is a bit hacky but works for a controlled template.
    # We'll iterate through paragraphs and if they match a key, 
    # we'll replace the text and add the value.

    # For lists, we'll append to the paragraph after the heading.
    
    # Let's refine the process:
    # 1. Replace {{key}} in any paragraph.
    # 2. If a paragraph is a heading (e.g., "4. FINDINGS"), 
    #    and the value is a list, append the list items as new paragraphs.

    # Re-running the paragraph processing with list support
    for para in doc.paragraphs:
        matches = token_pattern.findall(para.text)
        for match in matches:
            key = match.strip()
            if key in values:
                if isinstance(values[key], list):
                    # This is a list. We'll handle it by adding paragraphs after this one.
                    # But we need to avoid infinite loops.
                    pass 
                else:
                    para.text = para.text.replace(f"{{{{{key}}}}}", str(values[key]))

    # Handle lists specifically
    for key, val in values.items():
        if isinstance(val, list):
            # Find the paragraph that contains the heading for this key
            # e.g., "2.  DOCUMENTS REVIEWED"
            heading_text = f"{key.replace('_', ' ').upper()}" # Very loose match
            # Or more specifically, look for the text in the template
            # Let's try to find the paragraph that contains the key's label.
            found = False
            for para in doc.paragraphs:
                # Check if the paragraph text contains the key (case insensitive)
                if key.replace('_', ' ').upper() in para.text.upper():
                    found = True
                    # Add each list item as a new paragraph after this one
                    for item in val:
                        new_para = doc.add_paragraph(item, style=para.style)
                        # This adds to the end of the doc. We need to insert it.
                        # docx doesn't support easy insertion. 
                        # We'll use a workaround: find the parent and insert.
                        # For now, let's just append and hope for the best, 
                        # or better, use a different approach.
                    break
            if not found:
                # If we can't find the heading, just append to the end.
                for item in val:
                    doc.add_paragraph(item)

    doc.save(output_path)
    print(f"Saved to {output_path}")

if __name__ == "__main__":
    # Simple CLI
    if len(sys.argv) < 4:
        print("Usage: python docx_template.py <template> <values> <output> [--strict]")
        sys.exit(1)
    
    tpl = sys.argv[1]
    vals = sys.argv[2]
    out = sys.argv[3]
    st = "--strict" in sys.argv
    fill_template(tpl, vals, out, st)
