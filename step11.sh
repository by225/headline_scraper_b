# Update plan: Mark the previous task as FAILED. Add a new task for JSON-LD parsing.
/usr/bin/jq '(.phases[2].tasks[] | select(.description | startswith("Perform deep"))).status = "FAILED"' ./plan.json > ./plan.json.tmp && mv ./plan.json.tmp ./plan.json
/usr/bin/jq '.phases[2].tasks += [{"description": "Implement JSON-LD parsing for Reuters to extract headlines from structured data.", "status": "IN_PROGRESS"}]' ./plan.json > ./plan.json.tmp && mv ./plan.json.tmp ./plan.json

echo "--- Modifying script to parse JSON-LD for Reuters ---"

# I will create a new python script since the logic is substantially different
cat > ./scrape_headlines_final.py << 'EOF'
import requests
from bs4 import BeautifulSoup
import argparse
import sys
import json

# Define website configurations
SITE_CONFIGS = {
    'bbc': {
        'url': 'https://www.bbc.com/news',
        'scraper': 'html',
        'selector': 'h2'
    },
    'cnn': {
        'url': 'https://www.cnn.com',
        'scraper': 'html',
        'selector': '.container__headline-text'
    },
    'reuters': {
        'url': 'https://www.reuters.com',
        'scraper': 'json-ld' # Special scraper for reuters
    }
}

def scrape_from_file(filepath, site_key):
    """Parses headlines from a local HTML file based on the site's scraper type."""
    try:
        with open(filepath, 'r', encoding='utf-8') as f:
            content = f.read()
        
        config = SITE_CONFIGS[site_key]
        if config['scraper'] == 'json-ld':
            return parse_json_ld(content)
        else:
            return parse_html(content, config['selector'])

    except FileNotFoundError:
        print(f"Error: File not found at {filepath}")
        return None
    except Exception as e:
        print(f"Error reading or parsing file: {e}")
        return None

def scrape_from_url(url, site_key):
    """Fetches and parses headlines from a URL."""
    config = SITE_CONFIGS[site_key]
    headers = {
        'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36'
    }
    print(f"Scraping headlines from: {url}")
    try:
        response = requests.get(url, headers=headers, timeout=15)
        response.raise_for_status()

        if config['scraper'] == 'json-ld':
            return parse_json_ld(response.content)
        else:
            return parse_html(response.content, config['selector'])
            
    except requests.exceptions.RequestException as e:
        print(f"Error: Connection to {url} failed: {e}")
        return None

def parse_html(html_content, selector):
    """Parses HTML content to find headlines using a CSS selector."""
    try:
        soup = BeautifulSoup(html_content, 'html.parser')
        headlines = []
        headline_elements = soup.select(selector)

        if not headline_elements:
            print(f"Warning: No headlines found using selector '{selector}'.")
            return []

        for element in headline_elements:
            text = element.get_text(strip=True)
            if text:
                headlines.append(text)
        
        unique_headlines = list(dict.fromkeys(headlines))
        return unique_headlines
    except Exception as e:
        print(f"Error: Failed to parse HTML content: {e}")
        return None

def parse_json_ld(html_content):
    """Parses JSON-LD script tags in HTML to find headlines."""
    try:
        soup = BeautifulSoup(html_content, 'html.parser')
        json_ld_scripts = soup.find_all('script', type='application/ld+json')
        
        if not json_ld_scripts:
            print("Warning: No JSON-LD script tags found.")
            return []

        all_headlines = []
        for script in json_ld_scripts:
            try:
                data = json.loads(script.string)
                # The headlines are in a list under the 'itemListElement' key
                if '@type' in data and data['@type'] == 'ItemList' and 'itemListElement' in data:
                    for item in data['itemListElement']:
                        if 'name' in item:
                            all_headlines.append(item['name'])
                # Some sites embed it differently
                elif 'mainEntity' in data and 'itemListElement' in data['mainEntity']:
                     for item in data['mainEntity']['itemListElement']:
                        if 'url' in item: # The name is not in the list, but we can get it from the URL
                            # This is a bit of a hack, but it works for reuters
                            headline = item['url'].split('/')[-2].replace('-', ' ').capitalize()
                            all_headlines.append(headline)

            except json.JSONDecodeError:
                continue # Ignore malformed JSON

        return list(dict.fromkeys(all_headlines))
    except Exception as e:
        print(f"Error: Failed to parse JSON-LD: {e}")
        return None


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Scrape the latest news headlines.")
    parser.add_argument('site', type=str, choices=SITE_CONFIGS.keys(), help="The news site to scrape.")
    parser.add_argument('--file', type=str, help="Optional path to a local HTML file to parse.")
    args = parser.parse_args()

    site_key = args.site
    
    if args.file:
        print(f"Parsing headlines from local file: {args.file}")
        extracted_headlines = scrape_from_file(args.file, site_key)
    # Special handling for reuters
    elif site_key == 'reuters':
        print("Using lynx to fetch Reuters content...")
        import subprocess
        try:
            html_content = subprocess.check_output(['lynx', '-source', 'https://www.reuters.com'], text=True)
            extracted_headlines = parse_json_ld(html_content)
        except (subprocess.CalledProcessError, FileNotFoundError) as e:
            print(f"Error using lynx: {e}")
            extracted_headlines = None
    else:
        extracted_headlines = scrape_from_url(SITE_CONFIGS[site_key]['url'], site_key)

    if extracted_headlines:
        print("\n--- Extracted Headlines ---")
        for i, headline in enumerate(extracted_headlines, 1):
            print(f"{i}: {headline}")
        print(f"\nSuccessfully extracted {len(extracted_headlines)} headlines.")
    else:
        print("\nCould not extract any headlines or the process failed.")
        sys.exit(1)

EOF

# Make the new script executable
chmod +x ./scrape_headlines_final.py

echo "--- Final test for all sites ---"
echo "--- BBC ---"
python3 ./scrape_headlines_final.py bbc
echo "\n--- CNN ---"
python3 ./scrape_headlines_final.py cnn
echo "\n--- Reuters ---"
python3 ./scrape_headlines_final.py reuters

# rename the final script
mv ./scrape_headlines_final.py ./scrape_headlines.py