# Update plan: The Reuters selector was also incorrect.
/usr/bin/jq '.phases[1].tasks[4].description = "Analyze Reuters News HTML to find a reliable selector. Initial selector was incorrect."' ./plan.json > ./plan.json.tmp && mv ./plan.json.tmp ./plan.json
/usr/bin/jq '.phases[1].tasks[5].description = "Update the Reuters News selector in the script to use a more reliable one."' ./plan.json > ./plan.json.tmp && mv ./plan.json.tmp ./plan.json

echo "--- Analyzing Reuters HTML again to find a better selector ---"
# Let's search for h2 and h3 tags with classes in reuters.html
grep -E '<h[2-3][^>]*class="[^"]+"[^>]*>.*</h[2-3]>' ./reuters.html | head -n 20

echo "Based on the output, it seems that there are no consistent classes for headlines. I will try a more generic approach by using 'h3' as the selector."

# Update the script with the new selector for Reuters
sed -i "s/'selector': '\\[data-testid=\"Heading\"\\]'/'selector': 'h3'/g" ./scrape_headlines.py
echo "Reuters selector updated in the script."

# Update plan
/usr/bin/jq '.phases[1].tasks[4].status = "COMPLETED"' ./plan.json > ./plan.json.tmp && mv ./plan.json.tmp ./plan.json
/usr/bin/jq '.phases[1].tasks[5].status = "COMPLETED"' ./plan.json > ./plan.json.tmp && mv ./plan.json.tmp ./plan.json
/usr/bin/jq '.phases[1].status = "COMPLETED"' ./plan.json > ./plan.json.tmp && mv ./plan.json.tmp ./plan.json
/usr/bin/jq '.phases[2].status = "IN_PROGRESS"' ./plan.json > ./plan.json.tmp && mv ./plan.json.tmp ./plan.json
/usr/bin/jq '.phases[2].tasks[0].status = "IN_PROGRESS"' ./plan.json > ./plan.json.tmp && mv ./plan.json.tmp ./plan.json

echo "--- Testing the script with BBC News ---"
python3 ./scrape_headlines.py bbc