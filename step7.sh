# Update plan: Mark the Reuters test as FAILED and add a new task to investigate.
/usr/bin/jq '.phases[2].tasks[2].status = "FAILED"' ./plan.json > ./plan.json.tmp && mv ./plan.json.tmp ./plan.json
/usr/bin/jq '.phases[2].tasks += [{"description": "Investigate and fix 401 Unauthorized error for Reuters.", "status": "IN_PROGRESS"}]' ./plan.json > ./plan.json.tmp && mv ./plan.json.tmp ./plan.json


echo "--- Investigating Reuters connection issue ---"

echo "--- Attempting connection with curl (verbose) ---"
curl -v -L -A "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36" https://www.reuters.com > ./reuters_curl_verbose.log 2>&1

# Check the final HTTP status code from the verbose log
grep "< HTTP/" ./reuters_curl_verbose.log | tail -n 1

echo "\n--- Attempting connection with lynx ---"
lynx -dump -accept_all_cookies https://www.reuters.com > ./reuters_lynx.txt

if [ $? -eq 0 ]; then
    echo "Lynx connection successful. The site is accessible, but the Python script's request is being blocked."
    echo "This suggests more browser-like headers are needed."
else
    echo "Lynx connection also failed. The issue might be more complex, possibly IP-based blocking."
fi

# Let's look at the headers from the successful curl call from before, maybe something changed.
cat ./reuters_curl_verbose.log