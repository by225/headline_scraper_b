# Update plan: The previous task is complete, but the result was poor.
# I will mark it as complete and add a new task to refine the selector.
/usr/bin/jq '(.phases[2].tasks[] | select(.description | startswith("Modify script"))).status = "COMPLETED"' ./plan.json > ./plan.json.tmp && mv ./plan.json.tmp ./plan.json
/usr/bin/jq '.phases[2].tasks[2].status = "COMPLETED"' ./plan.json > ./plan.json.tmp && mv ./plan.json.tmp ./plan.json # Mark the original reuters test as complete since the script ran
/usr/bin/jq '.phases[2].tasks += [{"description": "Refine Reuters selector for better headline accuracy.", "status": "IN_PROGRESS"}]' ./plan.json > ./plan.json.tmp && mv ./plan.json.tmp ./plan.json


echo "--- Analyzing ./reuters.html for a better selector ---"
# Searching for class names that look like they belong to story headlines
grep -o 'class="media-story-card__heading__[^"]*"' ./reuters.html | head

echo "The class 'media-story-card__heading__' seems like a good candidate. I will use a 'starts with' selector."

# Update the script with the new, more specific selector for Reuters
sed -i "s/'selector': 'h3'/'selector': '[class^=\"media-story-card__heading__\"]'/g" ./scrape_headlines.py
echo "Reuters selector updated in the script."

echo "--- Re-testing the script with the refined selector for Reuters ---"
# Run the script again with the same downloaded file
python3 ./scrape_headlines.py reuters --file ./reuters.html