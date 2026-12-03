import time
import datetime
from selenium import webdriver
from selenium.webdriver.common.by import By
from selenium.webdriver.support.ui import WebDriverWait, Select
from selenium.webdriver.support import expected_conditions as EC

# --- Configuration ---
BASE_URL = "http://127.0.0.1:5000"
driver = webdriver.Chrome()
wait = WebDriverWait(driver, 25)

unique_id = int(time.time())
test_player_name = f"Selenium_{unique_id}"
# Ensure date is strictly YYYY-MM-DD
today_date = datetime.date.today().strftime("%Y-%m-%d") 

try:
    # --- STEP 1: LOGIN ---
    print("Step 1: Logging in...")
    driver.get(f"{BASE_URL}/login")
    wait.until(EC.visibility_of_element_located((By.ID, "username"))).send_keys("admin")
    driver.find_element(By.ID, "password").send_keys("markdarcy")
    driver.find_element(By.CSS_SELECTOR, "button.btn").click()

    # --- STEP 2: MANAGING PLAYERS ---
    print("Step 2: Managing Players...")
    driver.get(f"{BASE_URL}/players")
    games_dropdown = wait.until(EC.presence_of_element_located((By.ID, "gamesSelect")))
    wait.until(lambda d: len(Select(games_dropdown).options) > 0) 
    Select(games_dropdown).select_by_visible_text("PSLC 6 a side")
    driver.execute_script("arguments[0].dispatchEvent(new Event('change'))", games_dropdown)
    
    wait.until(EC.element_to_be_clickable((By.ID, "btnLoad"))).click()
    wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "#playersList li")))
    
    driver.find_element(By.ID, "btnAddPlayer").click()
    new_input = wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "#playersList li:last-child input")))
    new_input.clear()
    new_input.send_keys(test_player_name)
    
    print("Saving players...")
    driver.execute_script("arguments[0].click();", driver.find_element(By.ID, "btnSave"))
    time.sleep(1) 

    # --- STEP 3: TEAMS GENERATION & LOCKING ---
    print("Step 3: Generating Teams...")
    driver.get(f"{BASE_URL}/")
    
    # FIX: Use JavaScript to set the date to avoid the "60102" bug
    date_el = wait.until(EC.presence_of_element_located((By.ID, "gameDate")))
    driver.execute_script(f"arguments[0].value = '{today_date}';", date_el)
    driver.execute_script("arguments[0].dispatchEvent(new Event('change'))", date_el)
    print(f"Date set to: {today_date}")

    Select(driver.find_element(By.ID, "numPlayers")).select_by_value("12")

    # Select Players (State-Aware)
    to_uncheck = ["Alan", "Barry", "Bermo", "Brian", "DArcy", "Declan", "Ez"]
    wait.until(EC.presence_of_element_located((By.CLASS_NAME, "player-item")))
    checkboxes = driver.find_elements(By.CSS_SELECTOR, "#playerList input[type='checkbox']")
    for cb in checkboxes:
        name = cb.get_attribute("data-name")
        is_on = cb.is_selected()
        if name in to_uncheck and is_on:
            driver.execute_script("arguments[0].click();", cb)
        elif name not in to_uncheck and not is_on:
            driver.execute_script("arguments[0].click();", cb)

    driver.find_element(By.ID, "generateBtn").click()
    
    # Locking
    print("Locking teams...")
    lock_btn = wait.until(EC.element_to_be_clickable((By.ID, "lockBtn")))
    driver.execute_script("arguments[0].click();", lock_btn)
    time.sleep(0.5)
    driver.execute_script("arguments[0].click();", driver.find_element(By.ID, "unlockBtn"))
    time.sleep(0.5)
    driver.execute_script("arguments[0].click();", driver.find_element(By.ID, "lockBtn"))
    
    results_url = driver.find_element(By.ID, "goToResultsLink").get_attribute("href")
    driver.get(results_url)

    # --- STEP 4: SUBMIT RESULTS ---
    print("Step 4: Submitting Results...")
    # FIX: Use JavaScript for the results page date input too
    res_date_input = wait.until(EC.presence_of_element_located((By.ID, "gameDateInput")))
    driver.execute_script(f"arguments[0].value = '{today_date}';", res_date_input)
    
    driver.execute_script("arguments[0].click();", driver.find_element(By.ID, "loadTeamsBtn"))
    wait.until(EC.presence_of_element_located((By.CSS_SELECTOR, "#resultsBody tr[data-player-id]")))
    
    for sel in driver.find_elements(By.CLASS_NAME, "points-select"):
        Select(sel).select_by_value("1")
    
    driver.execute_script("arguments[0].click();", driver.find_element(By.ID, "submitResultsBtn"))

    # --- STEP 5: LOGOUT ---
    print("Step 5: Logging out...")
    wait.until(EC.element_to_be_clickable((By.LINK_TEXT, "Logout"))).click()
    
    print("\n--- TEST SUCCESSFUL ---")
    print(f"[SQL cleanup]:")
    print(f"UPDATE players SET active='0' WHERE name='{test_player_name}';")
    print(f"DELETE FROM locked_teams WHERE date='{today_date}';")
    print(f"DELETE FROM results WHERE match_date='{today_date}';")

except Exception as e:
    print(f"\nERROR: {e}")
finally:
    time.sleep(2)
    driver.quit()