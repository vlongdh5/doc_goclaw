#!/usr/bin/env python3
"""
Simple Mermaid to PNG Converter
Uses mermaid.ink API to convert Mermaid diagrams to PNG without Node.js dependencies.

Usage:
    python3 mermaid_to_png.py input.mermaid output.png
    python3 mermaid_to_png.py input.mermaid output.png --width 1200 --height 800
"""

import argparse
import requests
import base64
import zlib
import sys
from pathlib import Path

def compress_mermaid(mermaid_code: str) -> str:
    """Compress Mermaid code using deflate and base64 encode for mermaid.ink API."""
    # Compress using zlib with raw deflate
    compressed = zlib.compress(
        mermaid_code.encode('utf-8'),
        level=9
    )[2:-4]  # Remove zlib header and trailer
    
    # Base64 encode and make URL-safe
    encoded = base64.urlsafe_b64encode(compressed).decode('ascii')
    return encoded

def convert_mermaid_to_png(mermaid_file: str, output_file: str, width: int = 1200, height: int = 800):
    """Convert Mermaid file to PNG using mermaid.ink API."""
    
    # Read Mermaid file
    mermaid_path = Path(mermaid_file)
    if not mermaid_path.exists():
        print(f"❌ Error: File '{mermaid_file}' not found")
        sys.exit(1)
    
    mermaid_code = mermaid_path.read_text(encoding='utf-8')
    
    # Compress and encode
    print(f"📖 Reading: {mermaid_file}")
    print(f"📊 Diagram size: {len(mermaid_code)} characters")
    print("🗜️  Compressing...")
    
    compressed = compress_mermaid(mermaid_code)
    
    # Build mermaid.ink URL
    # Format: https://mermaid.ink/img/{compressed}?width={w}&height={h}&bg={color}
    url = f"https://mermaid.ink/img/{compressed}"
    params = {
        'width': width,
        'height': height,
        'bg': 'transparent',
        'type': 'png'
    }
    
    # Add query parameters
    param_str = '&'.join(f"{k}={v}" for k, v in params.items())
    full_url = f"{url}?{param_str}"
    
    print(f"🌐 API URL: {full_url[:100]}...")
    print("⬇️  Downloading PNG...")
    
    try:
        # Download PNG
        response = requests.get(full_url, timeout=30)
        response.raise_for_status()
        
        # Save to file
        output_path = Path(output_file)
        output_path.parent.mkdir(parents=True, exist_ok=True)
        output_path.write_bytes(response.content)
        
        file_size = output_path.stat().st_size
        print(f"✅ Success!")
        print(f"💾 Saved: {output_file}")
        print(f"📏 Size: {file_size / 1024:.1f} KB")
        print(f"🖼️  Dimensions: {width}x{height}")
        
    except requests.exceptions.Timeout:
        print("❌ Error: Request timeout (30s)")
        sys.exit(1)
    except requests.exceptions.RequestException as e:
        print(f"❌ Error: {e}")
        sys.exit(1)

def main():
    parser = argparse.ArgumentParser(
        description='Convert Mermaid diagram to PNG using mermaid.ink API'
    )
    
    parser.add_argument(
        'input',
        help='Input Mermaid file (.mermaid)'
    )
    
    parser.add_argument(
        'output',
        help='Output PNG file'
    )
    
    parser.add_argument(
        '--width', '-w',
        type=int,
        default=1200,
        help='Image width (default: 1200)'
    )
    
    parser.add_argument(
        '--height', '-H',
        type=int,
        default=800,
        help='Image height (default: 800)'
    )
    
    args = parser.parse_args()
    
    convert_mermaid_to_png(args.input, args.output, args.width, args.height)

if __name__ == '__main__':
    main()
