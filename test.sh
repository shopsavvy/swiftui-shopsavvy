#!/bin/bash
set -e

echo "=== swiftui-shopsavvy test ==="

echo "1. Resolving Swift package dependencies..."
swift package resolve 2>&1
echo "   PASS: Package dependencies resolved"

echo "2. Building package..."
swift build 2>&1
echo "   PASS: Package builds successfully"

echo "3. Verifying source files..."
SOURCES="Sources/ShopSavvyUI"
for f in "$SOURCES/ShopSavvyClient.swift" \
         "$SOURCES/Views/ProductCardView.swift" \
         "$SOURCES/Views/PriceComparisonView.swift" \
         "$SOURCES/Views/DealFeedView.swift" \
         "$SOURCES/ViewModels/ProductSearchViewModel.swift"; do
  if [ ! -f "$f" ]; then
    echo "   FAIL: Missing $f"
    exit 1
  fi
done
echo "   PASS: All source files present"

echo "4. Verifying actor pattern..."
if ! grep -q "public actor ShopSavvyUIClient" "$SOURCES/ShopSavvyClient.swift"; then
  echo "   FAIL: ShopSavvyUIClient is not an actor"
  exit 1
fi
echo "   PASS: ShopSavvyUIClient is an actor"

echo "5. Verifying @Observable view models..."
if ! grep -q "@Observable" "$SOURCES/ViewModels/ProductSearchViewModel.swift"; then
  echo "   FAIL: ProductSearchViewModel is not @Observable"
  exit 1
fi
echo "   PASS: View models use @Observable"

echo "6. Verifying SwiftUI views..."
for view in "ProductCardView" "PriceComparisonView" "DealFeedView"; do
  if ! grep -rq "public struct $view: View" "$SOURCES/Views/"; then
    echo "   FAIL: Missing SwiftUI view: $view"
    exit 1
  fi
done
echo "   PASS: All SwiftUI views present"

echo "7. Checking required files..."
for f in LICENSE README.md Package.swift .gitignore; do
  if [ ! -f "$f" ]; then
    echo "   FAIL: Missing $f"
    exit 1
  fi
done
echo "   PASS: All required files present"

echo ""
echo "All tests passed!"
