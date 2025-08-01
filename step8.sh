# Update plan: The investigation is complete. Now implementing the fix.
/usr/bin/jq '(.phases[2].tasks[] | select(.description | startswith("Investigate"))).status = "COMPLETED"' ./plan.json > ./plan.json.tmp && mv ./plan.json.tmp ./plan.json
/usr/bin/jq '.phases[2].tasks += [{"description": "Modify script to accept local file input and use lynx for Reuters.", "status": "IN_PROGRESS"}]' ./plan.json > ./plan.json.tmp && mv ./plan.json.tmp ./plan.json

echo "--- Modifying scrape_headlines.py to accept local file input ---"

cat > ./scrape_headlines.py << 'EOF'
import requests
from bs4 import BeautifulSoup
import argparse
import sys

# Define website configurations with their respective selectors
SITE_CONFIGS = {
    'bbc': {
        'url': 'https://www.bbc.com/news',
        'selector': 'h2'
    },
    'cnn': {
        'url': 'https://www.cnn.com',
        'selector': '.container__headline-text'
    },
    'reuters': {
        'url': 'https://www.reuters.com',
        'selector': 'h3'
    }
}

def scrape_from_file(filepath, selector):
    """Parses headlines from a local HTML file."""
    try:
        with open(filepath, 'r', encoding='utf-8') as f:
            content = f.read()
        return parse_html(content, selector)
    except FileNotFoundError:
        print(f"Error: File not found at {filepath}")
        return None
    except Exception as e:
        print(f"Error reading or parsing file: {e}")
        return None

def scrape_from_url(url, selector):
    """Fetches and parses headlines from a URL."""
    headers = {
        'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36'
    }
    print(f"Scraping headlines from: {url}")
    try:
        response = requests.get(url, headers=headers, timeout=15)
        response.raise_for_status()
        return parse_html(response.content, selector)
    except requests.exceptions.RequestException as e:
        print(f"Error: Connection to {url} failed: {e}")
        return None

def parse_html(html_content, selector):
    """Parses HTML content to find headlines."""
    try:
        soup = BeautifulSoup(html_content, 'html.parser')
        headlines = []
        headline_elements = soup.select(selector)

        if not headline_elements:
            print(f"Warning: No headlines found using selector '{selector}'. The website's layout may have changed.")
            return []

        for element in headline_elements:
            text = element.get_text(strip=True)
            if text:
                headlines.append(text)
        
        # Remove duplicates while preserving order
        unique_headlines = []
        seen = set()
        for headline in headlines:
            if headline not in seen:
                unique_headlines.append(headline)
                seen.add(headline)

        return unique_headlines
    except Exception as e:
        print(f"Error: Failed to parse HTML content: {e}")
        return None

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Scrape the latest news headlines from a given website.")
    parser.add_argument('site', type=str, choices=SITE_CONFIGS.keys(), help="The news site to scrape.")
    parser.add_argument('--file', type=str, help="Optional path to a local HTML file to parse instead of fetching from the URL.")
    args = parser.parse_args()

    site_key = args.site
    config = SITE_CONFIGS[site_key]
    
    if args.file:
        print(f"Parsing headlines from local file: {args.file}")
        extracted_headlines = scrape_from_file(args.file, config['selector'])
    else:
        extracted_headlines = scrape_from_url(config['url'], config['selector'])

    if extracted_headlines is not None:
        if extracted_headlines:
            print("\n--- Extracted Headlines ---")
            for i, headline in enumerate(extracted_headlines, 1):
                print(f"{i}: {headline}")
            print(f"\nSuccessfully extracted {len(extracted_headlines)} headlines.")
        else:
            print("\nCould not extract any headlines.")
    else:
        print("\nScraping process failed.")
        sys.exit(1)
EOF

echo "Script modified. Now using lynx to fetch Reuters HTML and parsing it from the file."

# Use lynx to get the HTML source
lynx -source https://www.reuters.com > ./reuters.html

# Run the script with the downloaded file
python3 ./scrape_headlines.py reuters --file ./reuters.html