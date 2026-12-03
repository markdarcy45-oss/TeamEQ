import os
from dotenv import load_dotenv

# Try to load the .env file
print("--- Initializing .env Test ---")
load_dotenv()

# Fetch the variables
db_url = os.environ.get("DATABASE_URL")
s_key = os.environ.get("SECRET_KEY")

# Check Database URL
if db_url:
    print(f"✅ DATABASE_URL found: {db_url[:20]}...") 
else:
    print("❌ DATABASE_URL NOT found!")

# Check Secret Key
if s_key:
    print(f"✅ SECRET_KEY found: {s_key[:10]}...")
else:
    print("❌ SECRET_KEY NOT found!")

# Final Verdict
if db_url and s_key:
    print("\n🎉 SUCCESS: Your .env file is configured correctly!")
else:
    print("\n⚠️  FAILURE: Check your file naming and location.")