
set -eu

echo "=================================="
echo " Running Portfolio Tests"
echo "=================================="

# Test 1: Main HTML file
if [ -f index.html ]; then
    echo "PASS: index.html exists"
else
    echo "FAIL: index.html is missing"
    exit 1
fi

# Test 2: Required asset directories
for dir in css js img; do
    if [ -d "$dir" ]; then
        echo "PASS: $dir directory exists"
    else
        echo "FAIL: $dir directory is missing"
        exit 1
    fi
done

# Test 3: HTML document structure
if grep -qi '<html' index.html; then
    echo "PASS: HTML document found"
else
    echo "FAIL: HTML tag not found"
    exit 1
fi

# Test 4: HTML title
if grep -qi '<title' index.html; then
    echo "PASS: Page title found"
else
    echo "FAIL: Page title missing"
    exit 1
fi

# Test 5: HTML body
if grep -qi '<body' index.html; then
    echo "PASS: Body element found"
else
    echo "FAIL: Body element missing"
    exit 1
fi

echo "=================================="
echo " ALL PORTFOLIO TESTS PASSED!"
echo "=================================="
