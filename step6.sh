# Update plan
/usr/bin/jq '.phases[2].tasks[1].status = "COMPLETED"' ./plan.json > ./plan.json.tmp && mv ./plan.json.tmp ./plan.json
/usr/bin/jq '.phases[2].tasks[2].status = "IN_PROGRESS"' ./plan.json > ./plan.json.tmp && mv ./plan.json.tmp ./plan.json

echo "--- Testing the script with Reuters News ---"
python3 ./scrape_headlines.py reuters