//+------------------------------------------------------------------+
//|                                                    Dashboard.mqh |
//|                                    Modern Dashboard Library v1.0 |
//|                                     Author: https://github.com/aeitroc |
//+------------------------------------------------------------------+
#ifndef __DASHBOARD_MQH__
#define __DASHBOARD_MQH__

#property copyright "Modern Dashboard Library"
#property version   "1.0"

#include "Main.mqh"

//+------------------------------------------------------------------+
//| Dashboard Manager Class - Simplified Interface for EAs          |
//+------------------------------------------------------------------+
class DashboardManager
{
private:
   MainDashboard*  m_dashboard;
   bool           m_isVisible;
   bool           m_keyboardEnabled;
   string         m_externalStatus;
   
public:
                  DashboardManager();
                 ~DashboardManager();
   
   // Core functionality
   bool           Initialize(int x = 10, int y = 10, int width = 400, int height = 300, 
                           int updateIntervalMs = 1000, bool showOnStart = true);
   void           Shutdown();
   
   // Event handlers - call these from your EA's event functions
   void           HandleTick();
   void           HandleTimer();
   void           HandleChartEvent(const int id, const long& lparam, const double& dparam, const string& sparam);
   
   // Dashboard control
   void           Show();
   void           Hide();
   void           Toggle();
   void           Refresh();
   void           UpdateComment();
   // External status text from EA (appended to dashboard comment)
   void           SetExternalStatus(string status);
   
   // Configuration
   void           SetUpdateInterval(int intervalMs);
   void           SetPosition(int x, int y);
   void           SetSize(int width, int height);
   void           EnableKeyboardShortcuts(bool enable = true) { m_keyboardEnabled = enable; }
   void           ConfigureClockWidget(color timeColor, color sessionColor, int sessionSpacing);
   void           CreateMainBackground(color backgroundColor);
   
   // Status
   bool           IsInitialized() const;
   bool           IsVisible() const { return m_isVisible; }
   datetime       GetLastUpdateTime() const;
   
   // Direct access to main dashboard (for advanced users)
   MainDashboard* GetDashboard() const { return m_dashboard; }
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
DashboardManager::DashboardManager()
{
   m_dashboard = NULL;
   m_isVisible = false;
   m_keyboardEnabled = false; // Disable keyboard shortcuts by default
   m_externalStatus = "";
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
DashboardManager::~DashboardManager()
{
   Shutdown();
}

//+------------------------------------------------------------------+
//| Initialize Dashboard                                             |
//+------------------------------------------------------------------+
bool DashboardManager::Initialize(int x, int y, int width, int height, int updateIntervalMs, bool showOnStart)
{
   if(m_dashboard != NULL)
      return true; // Already initialized
   
   Print("Initializing Modern Dashboard Library...");
   
   // Create dashboard instance
   m_dashboard = new MainDashboard();
   if(m_dashboard == NULL)
   {
      Print("Error: Failed to create dashboard instance");
      return false;
   }
   
   // Initialize dashboard
   if(!m_dashboard.Init(x, y, width, height))
   {
      Print("Error: Failed to initialize dashboard");
      delete m_dashboard;
      m_dashboard = NULL;
      return false;
   }
   
   // Configure dashboard
   m_dashboard.SetUpdateInterval(updateIntervalMs);
   
   // Show dashboard if requested
   if(showOnStart)
   {
      Show();
   }
   
   Print("Modern Dashboard Library initialized successfully");
   return true;
}

//+------------------------------------------------------------------+
//| Shutdown Dashboard                                               |
//+------------------------------------------------------------------+
void DashboardManager::Shutdown()
{
   if(m_dashboard == NULL)
      return;
   
   Print("Shutting down Modern Dashboard Library...");
   
   // Hide dashboard
   Hide();
   
   // Clean up dashboard
   delete m_dashboard;
   m_dashboard = NULL;
   
   // Clean up any remaining objects
   ObjectsDeleteAll(0, "ClockWidget_");
   ObjectsDeleteAll(0, "ChartWidget_");
   
   m_isVisible = false;
   Print("Modern Dashboard Library shut down");
}

//+------------------------------------------------------------------+
//| Handle Tick Event                                                |
//+------------------------------------------------------------------+
void DashboardManager::HandleTick()
{
   if(m_dashboard != NULL)
   {
      m_dashboard.OnTick();
   }
}

//+------------------------------------------------------------------+
//| Handle Timer Event                                               |
//+------------------------------------------------------------------+
void DashboardManager::HandleTimer()
{
   if(m_dashboard != NULL)
   {
      m_dashboard.OnTimer();
   }
}

//+------------------------------------------------------------------+
//| Handle Chart Event                                               |
//+------------------------------------------------------------------+
void DashboardManager::HandleChartEvent(const int id, const long& lparam, const double& dparam, const string& sparam)
{
   if(m_dashboard != NULL)
   {
      m_dashboard.OnChartEvent(id, lparam, dparam, sparam);
   }
   
   // Handle keyboard shortcuts if enabled
   if(m_keyboardEnabled && id == CHARTEVENT_KEYDOWN)
   {
      switch((int)lparam)
      {
         case 72: // 'H' key - Hide/Show dashboard
            Toggle();
            break;
            
         case 82: // 'R' key - Refresh dashboard
            Refresh();
            break;
            
         case 73: // 'I' key - Show dashboard info
            if(m_dashboard != NULL)
            {
               Print("=== Modern Dashboard Info ===");
               string initStatus = IsInitialized() ? "Initialized" : "Not Initialized";
               string visStatus = m_isVisible ? "Yes" : "No";
               Print("Status: ", initStatus);
               Print("Visible: ", visStatus);
               Print("Last Update: ", GetLastUpdateTime());
               Print("Keyboard Shortcuts:");
               Print("  H - Hide/Show Dashboard");
               Print("  R - Refresh Dashboard");
               Print("  I - Show This Info");
            }
            break;
      }
   }
}

//+------------------------------------------------------------------+
//| Show Dashboard                                                   |
//+------------------------------------------------------------------+
void DashboardManager::Show()
{
   if(m_dashboard != NULL && !m_isVisible)
   {
      m_dashboard.ShowAllWidgets();
      m_isVisible = true;
      Print("Dashboard is now visible");
   }
}

//+------------------------------------------------------------------+
//| Hide Dashboard                                                   |
//+------------------------------------------------------------------+
void DashboardManager::Hide()
{
   if(m_dashboard != NULL && m_isVisible)
   {
      m_dashboard.HideAllWidgets();
      m_isVisible = false;
      Print("Dashboard is now hidden");
   }
}

//+------------------------------------------------------------------+
//| Toggle Dashboard Visibility                                      |
//+------------------------------------------------------------------+
void DashboardManager::Toggle()
{
   if(m_isVisible)
      Hide();
   else
      Show();
}

//+------------------------------------------------------------------+
//| Refresh Dashboard                                                |
//+------------------------------------------------------------------+
void DashboardManager::Refresh()
{
   if(m_dashboard != NULL)
   {
      m_dashboard.UpdateAllWidgets();
      Print("Dashboard refreshed");
   }
}

//+------------------------------------------------------------------+
//| Update Comment Display                                           |
//+------------------------------------------------------------------+
void DashboardManager::UpdateComment()
{
   if(m_dashboard == NULL)
      return;
   
   string commentText = "";
   commentText += "=== Modern Dashboard v1.0 ===\n";
   string status = IsInitialized() ? "Active" : "Inactive";
   string visibility = m_isVisible ? "Yes" : "No";
   commentText += "Status: " + status + "\n";
   commentText += "Visible: " + visibility + "\n";
   commentText += "Last Update: " + TimeToString(GetLastUpdateTime(), TIME_MINUTES) + "\n";
   
   if(m_keyboardEnabled)
   {
      commentText += "\nKeyboard Shortcuts:\n";
      commentText += "H - Hide/Show Dashboard\n";
      commentText += "R - Refresh Dashboard\n";
      commentText += "I - Show Dashboard Info\n";
   }
   
   commentText += "\nCurrent Symbol: " + _Symbol + "\n";
   commentText += "Current Price: " + DoubleToString(SymbolInfoDouble(_Symbol, SYMBOL_BID), _Digits);

   if(StringLen(m_externalStatus) > 0)
   {
      commentText += "\n\n=== AI Status ===\n";
      commentText += m_externalStatus;
   }
   
   Comment(commentText);
   ChartRedraw();
}

//+------------------------------------------------------------------+
//| Set external status text                                         |
//+------------------------------------------------------------------+
void DashboardManager::SetExternalStatus(string status)
{
   m_externalStatus = status;
}

//+------------------------------------------------------------------+
//| Set Update Interval                                              |
//+------------------------------------------------------------------+
void DashboardManager::SetUpdateInterval(int intervalMs)
{
   if(m_dashboard != NULL)
   {
      m_dashboard.SetUpdateInterval(intervalMs);
   }
}

//+------------------------------------------------------------------+
//| Set Position                                                     |
//+------------------------------------------------------------------+
void DashboardManager::SetPosition(int x, int y)
{
   if(m_dashboard != NULL)
   {
      m_dashboard.SetPosition(x, y);
   }
}

//+------------------------------------------------------------------+
//| Set Size                                                         |
//+------------------------------------------------------------------+
void DashboardManager::SetSize(int width, int height)
{
   if(m_dashboard != NULL)
   {
      m_dashboard.SetSize(width, height);
   }
}

//+------------------------------------------------------------------+
//| Check if Initialized                                             |
//+------------------------------------------------------------------+
bool DashboardManager::IsInitialized() const
{
   return (m_dashboard != NULL && m_dashboard.IsInitialized());
}

//+------------------------------------------------------------------+
//| Get Last Update Time                                             |
//+------------------------------------------------------------------+
datetime DashboardManager::GetLastUpdateTime() const
{
   if(m_dashboard != NULL)
      return m_dashboard.GetLastUpdateTime();
   return 0;
}

//+------------------------------------------------------------------+
//| Configure Clock Widget                                           |
//+------------------------------------------------------------------+
void DashboardManager::ConfigureClockWidget(color timeColor, color sessionColor, int sessionSpacing)
{
   if(m_dashboard != NULL)
   {
      m_dashboard.ConfigureClockWidget(timeColor, sessionColor, sessionSpacing);
   }
}

//+------------------------------------------------------------------+
//| Create Main Background                                           |
//+------------------------------------------------------------------+
void DashboardManager::CreateMainBackground(color backgroundColor)
{
   if(m_dashboard != NULL)
   {
      m_dashboard.CreateMainBackground(backgroundColor);
   }
}

#endif // __DASHBOARD_MQH__
