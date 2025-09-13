//+------------------------------------------------------------------+
//|                                                 EAProtection.mqh |
//|                                    EA Protection System v1.0     |
//|                                      Author: https://github.com/aeitroc |
//+------------------------------------------------------------------+
#ifndef __EA_PROTECTION_MQH__
#define __EA_PROTECTION_MQH__

#property copyright "EA Protection System v1.0"
#property version   "1.0"

//+------------------------------------------------------------------+
//| EA Protection Enums                                              |
//+------------------------------------------------------------------+
enum ENUM_ACCOUNT_TYPE_RESTRICTION
{
   ACCOUNT_ANY = 0,        // Allow both Demo and Real accounts
   ACCOUNT_DEMO_ONLY = 1,  // Allow Demo accounts only
   ACCOUNT_REAL_ONLY = 2   // Allow Real accounts only
};

//+------------------------------------------------------------------+
//| EA Protection Class                                              |
//+------------------------------------------------------------------+
class EAProtection
{
private:
   // Protection settings
   ENUM_ACCOUNT_TYPE_RESTRICTION m_accountTypeRestriction;
   datetime                      m_expirationDate;
   string                        m_allowedBroker;
   bool                          m_isProtectionEnabled;
   
   // Internal state
   bool                          m_isValidated;
   string                        m_lastError;
   bool                          m_dialogShown;

public:
                                 EAProtection();
                                ~EAProtection();
   
   // Configuration methods
   void                          SetAccountTypeRestriction(ENUM_ACCOUNT_TYPE_RESTRICTION restriction);
   void                          SetExpirationDate(datetime expiration);
   void                          SetAllowedBroker(string brokerName);
   void                          EnableProtection(bool enable = true);
   
   // Validation methods
   bool                          ValidateEA(bool showDialog = true);
   bool                          IsValid() const { return m_isValidated; }
   string                        GetLastError() const { return m_lastError; }
   
   // Information methods
   string                        GetAccountInfo();
   string                        GetProtectionStatus();
   void                          ShowProtectionDialog(string title, string message, bool isError = true);

private:
   // Internal validation methods
   bool                          ValidateAccountType();
   bool                          ValidateExpirationDate();
   bool                          ValidateBroker();
   
   // Utility methods
   string                        GetAccountTypeString(int account_type);
   string                        FormatDateTime(datetime dt);
   void                          SetError(string error);
   void                          LogProtectionInfo();
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
EAProtection::EAProtection()
{
   m_accountTypeRestriction = ACCOUNT_ANY;
   m_expirationDate = 0;
   m_allowedBroker = "";
   m_isProtectionEnabled = true;
   m_isValidated = false;
   m_lastError = "";
   m_dialogShown = false;
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
EAProtection::~EAProtection()
{
   // Cleanup if needed
}

//+------------------------------------------------------------------+
//| Set Account Type Restriction                                     |
//+------------------------------------------------------------------+
void EAProtection::SetAccountTypeRestriction(ENUM_ACCOUNT_TYPE_RESTRICTION restriction)
{
   m_accountTypeRestriction = restriction;
   m_isValidated = false; // Force re-validation
   m_dialogShown = false; // Allow dialog to show again
}

//+------------------------------------------------------------------+
//| Set Expiration Date                                              |
//+------------------------------------------------------------------+
void EAProtection::SetExpirationDate(datetime expiration)
{
   m_expirationDate = expiration;
   m_isValidated = false; // Force re-validation
   m_dialogShown = false; // Allow dialog to show again
}

//+------------------------------------------------------------------+
//| Set Allowed Broker                                               |
//+------------------------------------------------------------------+
void EAProtection::SetAllowedBroker(string brokerName)
{
   m_allowedBroker = brokerName;
   m_isValidated = false; // Force re-validation
   m_dialogShown = false; // Allow dialog to show again
}

//+------------------------------------------------------------------+
//| Enable/Disable Protection                                        |
//+------------------------------------------------------------------+
void EAProtection::EnableProtection(bool enable)
{
   m_isProtectionEnabled = enable;
   m_isValidated = false; // Force re-validation
   m_dialogShown = false; // Allow dialog to show again
}

//+------------------------------------------------------------------+
//| Main Validation Method                                           |
//+------------------------------------------------------------------+
bool EAProtection::ValidateEA(bool showDialog)
{
   // If already validated and dialog was shown, return cached result
   if(m_isValidated && m_dialogShown)
   {
      return true;
   }
   
   m_isValidated = false;
   m_lastError = "";
   
   // If protection is disabled, always return true
   if(!m_isProtectionEnabled)
   {
      m_isValidated = true;
      SetError("Protection disabled - EA allowed to run");
      
      // Show warning dialog that protection is disabled (only once)
      if(showDialog && !m_dialogShown)
      {
         string warningMessage = "EA PROTECTION DISABLED\n\n";
         warningMessage += "WARNING: The EA protection system is currently disabled.\n\n";
         warningMessage += "This means the EA will run without any restrictions:\n";
         warningMessage += "• No account type validation\n";
         warningMessage += "• No expiration date checking\n";
         warningMessage += "• No broker restrictions\n\n";
         warningMessage += "Account Information:\n";
         warningMessage += "• Account: " + IntegerToString(AccountInfoInteger(ACCOUNT_LOGIN)) + "\n";
         warningMessage += "• Type: " + GetAccountTypeString((int)AccountInfoInteger(ACCOUNT_TRADE_MODE)) + "\n";
         warningMessage += "• Broker: " + AccountInfoString(ACCOUNT_COMPANY) + "\n\n";
         warningMessage += "Enable protection in EA settings for security.";
         
         ShowProtectionDialog("EA Protection - Disabled", warningMessage, false);
         m_dialogShown = true;
      }
      
      return true;
   }
   
   Print("=== EA Protection Validation Started ===");
   LogProtectionInfo();
   
   // Validate account type
   if(!ValidateAccountType())
   {
      return false;
   }
   
   // Validate expiration date
   if(!ValidateExpirationDate())
   {
      return false;
   }
   
   // Validate broker
   if(!ValidateBroker())
   {
      return false;
   }
   
   // All validations passed
   m_isValidated = true;
   SetError("All protection checks passed - EA authorized to run");
   Print("=== EA Protection Validation: SUCCESS ===");
   
   // Show success dialog (only once)
   if(showDialog && !m_dialogShown)
   {
      string successMessage = "EA PROTECTION VALIDATION SUCCESSFUL\n\n";
      successMessage += "All protection checks have passed.\n";
      successMessage += "The EA is authorized to run.\n\n";
      successMessage += "Account Information:\n";
      successMessage += "• Account: " + IntegerToString(AccountInfoInteger(ACCOUNT_LOGIN)) + "\n";
      successMessage += "• Type: " + GetAccountTypeString((int)AccountInfoInteger(ACCOUNT_TRADE_MODE)) + "\n";
      successMessage += "• Broker: " + AccountInfoString(ACCOUNT_COMPANY) + "\n";
      
      if(m_expirationDate > 0)
      {
         int daysRemaining = (int)((m_expirationDate - TimeCurrent()) / 86400);
         successMessage += "• License Valid Until: " + FormatDateTime(m_expirationDate) + "\n";
         successMessage += "• Days Remaining: " + IntegerToString(daysRemaining) + "\n";
      }
      
      ShowProtectionDialog("EA Protection - Authorized", successMessage, false);
      m_dialogShown = true;
   }
   
   return true;
}

//+------------------------------------------------------------------+
//| Validate Account Type                                            |
//+------------------------------------------------------------------+
bool EAProtection::ValidateAccountType()
{
   if(m_accountTypeRestriction == ACCOUNT_ANY)
   {
      Print("Account Type Check: PASSED (Any account type allowed)");
      return true;
   }
   
   int currentAccountType = (int)AccountInfoInteger(ACCOUNT_TRADE_MODE);
   string currentTypeStr = GetAccountTypeString(currentAccountType);
   
   bool isValid = false;
   string requiredTypeStr = "";
   
   switch(m_accountTypeRestriction)
   {
      case ACCOUNT_DEMO_ONLY:
         isValid = (currentAccountType == ACCOUNT_TRADE_MODE_DEMO);
         requiredTypeStr = "Demo Only";
         break;
         
      case ACCOUNT_REAL_ONLY:
         isValid = (currentAccountType == ACCOUNT_TRADE_MODE_REAL);
         requiredTypeStr = "Real Only";
         break;
   }
   
   if(isValid)
   {
      Print("Account Type Check: PASSED (Current: ", currentTypeStr, ", Required: ", requiredTypeStr, ")");
      return true;
   }
   else
   {
      SetError("Account type restriction failed. Current: " + currentTypeStr + ", Required: " + requiredTypeStr);
      Print("Account Type Check: FAILED - ", m_lastError);
      
      // Show user-friendly dialog (only once)
      if(!m_dialogShown)
      {
         string dialogMessage = "EA ACCOUNT TYPE RESTRICTION\n\n";
         dialogMessage += "This EA is restricted to " + requiredTypeStr + " accounts only.\n\n";
         dialogMessage += "Current Account Details:\n";
         dialogMessage += "• Account Type: " + currentTypeStr + "\n";
         dialogMessage += "• Account Number: " + IntegerToString(AccountInfoInteger(ACCOUNT_LOGIN)) + "\n";
         dialogMessage += "• Broker: " + AccountInfoString(ACCOUNT_COMPANY) + "\n\n";
         dialogMessage += "Please use the correct account type to run this EA.";
         
         ShowProtectionDialog("Account Type Restriction", dialogMessage);
         m_dialogShown = true;
      }
      return false;
   }
}

//+------------------------------------------------------------------+
//| Validate Expiration Date                                         |
//+------------------------------------------------------------------+
bool EAProtection::ValidateExpirationDate()
{
   if(m_expirationDate == 0)
   {
      Print("Expiration Check: PASSED (No expiration date set)");
      return true;
   }
   
   datetime currentTime = TimeCurrent();
   
   if(currentTime <= m_expirationDate)
   {
      int daysRemaining = (int)((m_expirationDate - currentTime) / 86400);
      Print("Expiration Check: PASSED (", daysRemaining, " days remaining until ", FormatDateTime(m_expirationDate), ")");
      
      // Warning if less than 7 days remaining
      if(daysRemaining <= 7)
      {
         Print("WARNING: EA will expire in ", daysRemaining, " days!");
      }
      
      return true;
   }
   else
   {
      SetError("EA has expired. Expiration date was: " + FormatDateTime(m_expirationDate));
      Print("Expiration Check: FAILED - ", m_lastError);
      
      // Show user-friendly dialog (only once)
      if(!m_dialogShown)
      {
         string dialogMessage = "EA EXPIRATION NOTICE\n\n";
         dialogMessage += "This EA has expired and cannot be used.\n\n";
         dialogMessage += "Expiration Details:\n";
         dialogMessage += "• Expiration Date: " + FormatDateTime(m_expirationDate) + "\n";
         dialogMessage += "• Current Date: " + FormatDateTime(TimeCurrent()) + "\n\n";
         dialogMessage += "Please contact the EA provider for an updated version\n";
         dialogMessage += "or license renewal.";
         
         ShowProtectionDialog("EA Expired", dialogMessage);
         m_dialogShown = true;
      }
      return false;
   }
}

//+------------------------------------------------------------------+
//| Validate Broker                                                  |
//+------------------------------------------------------------------+
bool EAProtection::ValidateBroker()
{
   if(m_allowedBroker == "" || m_allowedBroker == "ANY")
   {
      Print("Broker Check: PASSED (Any broker allowed)");
      return true;
   }
   
   string currentBroker = AccountInfoString(ACCOUNT_COMPANY);
   
   // Case-insensitive comparison
   string allowedBrokerUpper = m_allowedBroker;
   string currentBrokerUpper = currentBroker;
   StringToUpper(allowedBrokerUpper);
   StringToUpper(currentBrokerUpper);
   
   if(StringFind(currentBrokerUpper, allowedBrokerUpper) >= 0)
   {
      Print("Broker Check: PASSED (Current: '", currentBroker, "', Allowed: '", m_allowedBroker, "')");
      return true;
   }
   else
   {
      SetError("Broker restriction failed. Current broker: '" + currentBroker + "', Required: '" + m_allowedBroker + "'");
      Print("Broker Check: FAILED - ", m_lastError);
      
      // Show user-friendly dialog (only once)
      if(!m_dialogShown)
      {
         string dialogMessage = "EA BROKER RESTRICTION\n\n";
         dialogMessage += "This EA is restricted to specific brokers only.\n\n";
         dialogMessage += "Broker Details:\n";
         dialogMessage += "• Current Broker: " + currentBroker + "\n";
         dialogMessage += "• Required Broker: " + m_allowedBroker + "\n";
         dialogMessage += "• Server: " + AccountInfoString(ACCOUNT_SERVER) + "\n\n";
         dialogMessage += "Please use an account with the authorized broker\n";
         dialogMessage += "to run this EA.";
         
         ShowProtectionDialog("Broker Restriction", dialogMessage);
         m_dialogShown = true;
      }
      return false;
   }
}

//+------------------------------------------------------------------+
//| Get Account Type String                                          |
//+------------------------------------------------------------------+
string EAProtection::GetAccountTypeString(int account_type)
{
   switch(account_type)
   {
      case ACCOUNT_TRADE_MODE_DEMO:    return "Demo";
      case ACCOUNT_TRADE_MODE_CONTEST: return "Contest";
      case ACCOUNT_TRADE_MODE_REAL:    return "Real";
      default:                         return "Unknown";
   }
}

//+------------------------------------------------------------------+
//| Format DateTime                                                  |
//+------------------------------------------------------------------+
string EAProtection::FormatDateTime(datetime dt)
{
   return TimeToString(dt, TIME_DATE | TIME_MINUTES);
}

//+------------------------------------------------------------------+
//| Set Error Message                                                |
//+------------------------------------------------------------------+
void EAProtection::SetError(string error)
{
   m_lastError = error;
}

//+------------------------------------------------------------------+
//| Log Protection Information                                       |
//+------------------------------------------------------------------+
void EAProtection::LogProtectionInfo()
{
   Print("Protection Settings:");
   
   // Account type restriction
   string accountRestriction = "";
   switch(m_accountTypeRestriction)
   {
      case ACCOUNT_ANY:       accountRestriction = "Any"; break;
      case ACCOUNT_DEMO_ONLY: accountRestriction = "Demo Only"; break;
      case ACCOUNT_REAL_ONLY: accountRestriction = "Real Only"; break;
   }
   Print("  - Account Type: ", accountRestriction);
   
   // Expiration date
   if(m_expirationDate > 0)
   {
      Print("  - Expiration: ", FormatDateTime(m_expirationDate));
   }
   else
   {
      Print("  - Expiration: No expiration");
   }
   
   // Broker restriction
   if(m_allowedBroker != "")
   {
      Print("  - Allowed Broker: '", m_allowedBroker, "'");
   }
   else
   {
      Print("  - Allowed Broker: Any");
   }
   
   Print("Current Account Information:");
   Print("  - Account Type: ", GetAccountTypeString((int)AccountInfoInteger(ACCOUNT_TRADE_MODE)));
   Print("  - Broker: '", AccountInfoString(ACCOUNT_COMPANY), "'");
   Print("  - Account Number: ", AccountInfoInteger(ACCOUNT_LOGIN));
   Print("  - Current Time: ", FormatDateTime(TimeCurrent()));
}

//+------------------------------------------------------------------+
//| Get Account Information                                          |
//+------------------------------------------------------------------+
string EAProtection::GetAccountInfo()
{
   string info = "";
   info += "Account: " + IntegerToString(AccountInfoInteger(ACCOUNT_LOGIN)) + "\n";
   info += "Type: " + GetAccountTypeString((int)AccountInfoInteger(ACCOUNT_TRADE_MODE)) + "\n";
   info += "Broker: " + AccountInfoString(ACCOUNT_COMPANY) + "\n";
   info += "Server: " + AccountInfoString(ACCOUNT_SERVER) + "\n";
   info += "Currency: " + AccountInfoString(ACCOUNT_CURRENCY) + "\n";
   return info;
}

//+------------------------------------------------------------------+
//| Get Protection Status                                            |
//+------------------------------------------------------------------+
string EAProtection::GetProtectionStatus()
{
   string status = "";
   status += "Protection Enabled: " + (m_isProtectionEnabled ? "Yes" : "No") + "\n";
   status += "Validation Status: " + (m_isValidated ? "PASSED" : "FAILED") + "\n";
   
   if(m_lastError != "")
   {
      status += "Last Message: " + m_lastError + "\n";
   }
   
   // Show restrictions
   if(m_isProtectionEnabled)
   {
      status += "\nActive Restrictions:\n";
      
      if(m_accountTypeRestriction != ACCOUNT_ANY)
      {
         string restriction = (m_accountTypeRestriction == ACCOUNT_DEMO_ONLY) ? "Demo Only" : "Real Only";
         status += "- Account Type: " + restriction + "\n";
      }
      
      if(m_expirationDate > 0)
      {
         status += "- Expires: " + FormatDateTime(m_expirationDate) + "\n";
      }
      
      if(m_allowedBroker != "")
      {
         status += "- Broker: " + m_allowedBroker + "\n";
      }
   }
   
   return status;
}

//+------------------------------------------------------------------+
//| Show Protection Dialog                                           |
//+------------------------------------------------------------------+
void EAProtection::ShowProtectionDialog(string title, string message, bool isError = true)
{
   // Determine dialog icon based on error status
   int dialogFlags = MB_OK;
   if(isError)
   {
      dialogFlags |= MB_ICONSTOP;  // Red X icon for errors
   }
   else
   {
      dialogFlags |= MB_ICONINFORMATION;  // Blue i icon for success
   }
   
   // Show the message dialog
   MessageBox(message, title, dialogFlags);
   
   // Also log to console for record keeping
   if(isError)
   {
      Print("=== PROTECTION ERROR DIALOG ===");
      Print("Title: ", title);
      Print("Message: ", message);
   }
   else
   {
      Print("=== PROTECTION SUCCESS DIALOG ===");
      Print("Title: ", title);
   }
}

#endif // __EA_PROTECTION_MQH__