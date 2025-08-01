# Update the plan to mark all phases as COMPLETED
/usr/bin/jq '.phases[0].status = "COMPLETED"' ./plan.json > ./plan.json.tmp && mv ./plan.json.tmp ./plan.json
/usr/bin/jq '.phases[1].status = "COMPLETED"' ./plan.json > ./plan.json.tmp && mv ./plan.json.tmp ./plan.json
/usr/bin/jq '.phases[2].status = "COMPLETED"' ./plan.json > ./plan.json.tmp && mv ./plan.json.tmp ./plan.json
/usr/bin/jq '.phases[2].tasks[].status = "COMPLETED"' ./plan.json > ./plan.json.tmp && mv ./plan.json.tmp ./plan.json
/usr/bin/jq '.phases[3].status = "IN_PROGRESS"' ./plan.json > ./plan.json.tmp && mv ./plan.json.tmp ./plan.json
/usr/bin/jq '.phases[3].tasks[0].status = "COMPLETED"' ./plan.json > ./plan.json.tmp && mv ./plan.json.tmp ./plan.json
/usr/bin/jq '.phases[3].tasks[1].status = "IN_PROGRESS"' ./plan.json > ./plan.json.tmp && mv ./plan.json.tmp ./plan.json

# Copy the final script to the user's directory
cp ./scrape_headlines.py ./scrape_headlines_final.py

/usr/bin/jq '.phases[3].tasks[1].status = "COMPLETED"' ./plan.json > ./plan.json.tmp && mv ./plan.json.tmp ./plan.json
/usr/bin/jq '.phases[3].status = "COMPLETED"' ./plan.json > ./plan.json.tmp && mv ./plan.json.tmp ./plan.json

echo "Final script copied to ./scrape_headlines_final.py"