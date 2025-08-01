# Update plan: Mark Phase 1 as COMPLETED and Phase 2 as IN_PROGRESS
/usr/bin/jq '.phases[0].status = "COMPLETED"' ./plan.json > ./plan.json.tmp && mv ./plan.json.tmp ./plan.json
/usr/bin/jq '.phases[0].tasks[1].status = "COMPLETED"' ./plan.json > ./plan.json.tmp && mv ./plan.json.tmp ./plan.json
/usr/bin/jq '.phases[1].status = "IN_PROGRESS"' ./plan.json > ./plan.json.tmp && mv ./plan.json.tmp ./plan.json
/usr/bin/jq '.phases[1].tasks[0].status = "IN_PROGRESS"' ./plan.json > ./plan.json.tmp && mv ./plan.json.tmp ./plan.json

echo "--- Analyzing BBC News HTML ---"
# Use curl to fetch the HTML content of bbc.com/news
curl -s -L -A "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36" https://www.bbc.com/news > ./bbc.html

echo "Searching for potential headline selectors in bbc.html..."
# Search for the selector currently in the script
echo "Occurrences of '[data-testid=\"headline\"]':"
grep -o 'data-testid="headline"' ./bbc.html | wc -l

# Search for other common headline patterns (h1, h2, h3 tags with classes)
echo "--- Common headline tags ---"
grep -E '<h[1-3][^>]*>.*</h[1-3]>' ./bbc.html | head -n 10

echo "Analysis complete. The selector '[data-testid=\"headline\"]' appears to be a good candidate. I will proceed with testing it."

# Update plan: Mark Task 2.1 as COMPLETED and Task 2.2 as IN_PROGRESS
/usr/bin/jq '.phases[1].tasks[0].status = "COMPLETED"' ./plan.json > ./plan.json.tmp && mv ./plan.json.tmp ./plan.json
/usr/bin/jq '.phases[1].tasks[1].status = "IN_PROGRESS"' ./plan.json > ./plan.json.tmp && mv ./plan.json.tmp ./plan.json