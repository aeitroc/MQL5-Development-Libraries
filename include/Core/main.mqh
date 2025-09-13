//+------------------------------------------------------------------+
//|                                                         Main.mqh |
//|                                    Modern Dashboard Library v1.0 |
//|                                     Author: https://github.com/aeitroc |
//+------------------------------------------------------------------+
#property copyright "Modern Dashboard Library"
#property version   "1.0"

#include "../Widgets/WidgetBase.mqh"
#include "../Widgets/ClockWidget.mqh"
#include "../Widgets/ChartWidget.mqh"
#include "../Widgets/CorrelationWidget.mqh"
#include "../Utils/DataFetcher.mqh"

//+------------------------------------------------------------------+
//| Main Dashboard Controller Class                                  |
//+------------------------------------------------------------------+
class MainDashboard
{
private:
   // Widget instances
   ClockWidget*     m_clockWidget;
   ChartWidget*     m_chartWidget;
   
   // Utility instances
   DataFetcher*     m_dataFetcher;
   
   // Dashboard properties
   int              m_updateInterval;
   bool             m_isInitialized;
   datetime         m_lastUpdate;
   
   // UI properties
   int              m_dashboardX;
   int              m_dashboardY;
   int              m_dashboardWidth;
   int              m_dashboardHeight;
   string           m_mainBackgroundName;

public:
   // Constructor/Destructor
                    MainDashboard();
                   ~MainDashboard();
   
   // Core methods
   bool             Init(int x = 10, int y = 10, int width = 400, int height = 300);
   void             Deinit();
   void             OnTimer();
   void             OnTick();
   void             OnChartEvent(const int id, const long& lparam, const double& dparam, const string& sparam);
   
   // Widget management
   void             UpdateAllWidgets();
   void             ShowAllWidgets();
   void             HideAllWidgets();
   
   // Configuration
   void             SetUpdateInterval(int intervalMs) { m_updateInterval = intervalMs; }
   void             SetPosition(int x, int y) { m_dashboardX = x; m_dashboardY = y; }
   void             SetSize(int width, int height) { m_dashboardWidth = width; m_dashboardHeight = height; }
   void             ConfigureClockWidget(color timeColor, color sessionColor, int sessionSpacing);
   void             CreateMainBackground(color backgroundColor);
   
   // Status
   bool             IsInitialized() const { return m_isInitialized; }
   datetime         GetLastUpdateTime() const { return m_lastUpdate; }
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
MainDashboard::MainDashboard()
{
   m_clockWidget = NULL;
   m_chartWidget = NULL;
   m_dataFetcher = NULL;
   
   m_updateInterval = 1000; // 1 second default
   m_isInitialized = false;
   m_lastUpdate = 0;
   
   m_dashboardX = 10;
   m_dashboardY = 10;
   m_dashboardWidth = 400;
   m_dashboardHeight = 300;
   m_mainBackgroundName = "MainDashboard_Background";
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
MainDashboard::~MainDashboard()
{
   Deinit();
}

//+------------------------------------------------------------------+
//| Initialize Dashboard                                             |
//+------------------------------------------------------------------+
bool MainDashboard::Init(int x, int y, int width, int height)
{
   if(m_isInitialized)
      return true;
   
   SetPosition(x, y);
   SetSize(width, height);
   
   // Initialize data fetcher
   m_dataFetcher = new DataFetcher();
   if(!m_dataFetcher.Init())
   {
      Print("Failed to initialize DataFetcher");
      return false;
   }
   
   // Do not initialize clock/session widget to avoid overlay
   m_clockWidget = NULL;
   
   // ChartWidget disabled to prevent interference with price display
   // m_chartWidget = new ChartWidget();
   // if(!m_chartWidget.Init(m_dashboardX + 10, m_dashboardY + 260, 380, 150))
   // {
   //    Print("Failed to initialize ChartWidget");
   //    return false;
   // }
   
   m_isInitialized = true;
   m_lastUpdate = TimeCurrent();
   
   Print("Modern Dashboard initialized successfully");
   return true;
}
//+------------------------------------------------------------------+
//| Deinitialize Dashboard                                           |
//+------------------------------------------------------------------+
void MainDashboard::Deinit()
{
   // Clean up main background
   ObjectDelete(0, m_mainBackgroundName);
   
   if(m_clockWidget != NULL)
   {
      delete m_clockWidget;
      m_clockWidget = NULL;
   }
   
   if(m_chartWidget != NULL)
   {
      delete m_chartWidget;
      m_chartWidget = NULL;
   }
   
   if(m_dataFetcher != NULL)
   {
      delete m_dataFetcher;
      m_dataFetcher = NULL;
   }
   
   m_isInitialized = false;
}

//+------------------------------------------------------------------+
//| Timer Event Handler                                              |
//+------------------------------------------------------------------+
void MainDashboard::OnTimer()
{
   if(!m_isInitialized)
      return;
   
   static datetime lastTimerUpdate = 0;
   datetime currentTime = TimeCurrent();
   
   if(currentTime - lastTimerUpdate >= m_updateInterval / 1000)
   {
      UpdateAllWidgets();
      lastTimerUpdate = currentTime;
      m_lastUpdate = currentTime;
   }
}

//+------------------------------------------------------------------+
//| Tick Event Handler                                               |
//+------------------------------------------------------------------+
void MainDashboard::OnTick()
{
   if(!m_isInitialized)
      return;
   
   // Update widgets that need real-time data
   if(m_chartWidget != NULL)
      m_chartWidget.OnTick();
}

//+------------------------------------------------------------------+
//| Chart Event Handler                                              |
//+------------------------------------------------------------------+
void MainDashboard::OnChartEvent(const int id, const long& lparam, const double& dparam, const string& sparam)
{
   if(!m_isInitialized)
      return;
   
   // Forward events to widgets
   if(m_clockWidget != NULL)
      m_clockWidget.OnChartEvent(id, lparam, dparam, sparam);
   
   if(m_chartWidget != NULL)
      m_chartWidget.OnChartEvent(id, lparam, dparam, sparam);
}

//+------------------------------------------------------------------+
//| Update All Widgets                                               |
//+------------------------------------------------------------------+
void MainDashboard::UpdateAllWidgets()
{
   // Clock widget disabled
   
   if(m_chartWidget != NULL)
      m_chartWidget.Update();
}

//+------------------------------------------------------------------+
//| Show All Widgets                                                 |
//+------------------------------------------------------------------+
void MainDashboard::ShowAllWidgets()
{
   // Clock widget disabled
   
   if(m_chartWidget != NULL)
      m_chartWidget.Show();
}

//+------------------------------------------------------------------+
//| Hide All Widgets                                                 |
//+------------------------------------------------------------------+
void MainDashboard::HideAllWidgets()
{
   // Clock widget disabled
   
   if(m_chartWidget != NULL)
      m_chartWidget.Hide();
}

//+------------------------------------------------------------------+
//| Configure Clock Widget                                           |
//+------------------------------------------------------------------+
void MainDashboard::ConfigureClockWidget(color timeColor, color sessionColor, int sessionSpacing)
{
   // Clock widget disabled; ignore configuration
}

//+------------------------------------------------------------------+
//| Create Main Dashboard Background                                 |
//+------------------------------------------------------------------+
void MainDashboard::CreateMainBackground(color backgroundColor)
{
   // Delete existing background if it exists
   ObjectDelete(0, m_mainBackgroundName);
   
   // Create main dashboard background rectangle
   if(ObjectCreate(0, m_mainBackgroundName, OBJ_RECTANGLE_LABEL, 0, 0, 0))
   {
      ObjectSetInteger(0, m_mainBackgroundName, OBJPROP_XDISTANCE, m_dashboardX);
      ObjectSetInteger(0, m_mainBackgroundName, OBJPROP_YDISTANCE, m_dashboardY);
      ObjectSetInteger(0, m_mainBackgroundName, OBJPROP_XSIZE, m_dashboardWidth);
      ObjectSetInteger(0, m_mainBackgroundName, OBJPROP_YSIZE, m_dashboardHeight);
      ObjectSetInteger(0, m_mainBackgroundName, OBJPROP_BGCOLOR, backgroundColor);
      // Note: OBJPROP_TRANSPARENCY not available in MQL5 for OBJ_RECTANGLE_LABEL
      ObjectSetInteger(0, m_mainBackgroundName, OBJPROP_BORDER_TYPE, BORDER_FLAT);
      ObjectSetInteger(0, m_mainBackgroundName, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, m_mainBackgroundName, OBJPROP_STYLE, STYLE_SOLID);
      ObjectSetInteger(0, m_mainBackgroundName, OBJPROP_WIDTH, 2);
      ObjectSetInteger(0, m_mainBackgroundName, OBJPROP_COLOR, C'60,60,60'); // Border color
      ObjectSetInteger(0, m_mainBackgroundName, OBJPROP_BACK, false); // Draw above chart (foreground)
      ObjectSetInteger(0, m_mainBackgroundName, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, m_mainBackgroundName, OBJPROP_SELECTED, false);
      ObjectSetInteger(0, m_mainBackgroundName, OBJPROP_HIDDEN, true);
      ObjectSetInteger(0, m_mainBackgroundName, OBJPROP_TIMEFRAMES, OBJ_ALL_PERIODS);
   }
}
