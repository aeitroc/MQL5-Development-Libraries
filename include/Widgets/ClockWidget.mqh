//+------------------------------------------------------------------+
//|                                               ClockWidget.mqh    |
//|                                    Modern Dashboard Library v1.0 |
//+------------------------------------------------------------------+
#ifndef __CLOCKWIDGET_MQH__
#define __CLOCKWIDGET_MQH__

#include "WidgetBase.mqh"

//+------------------------------------------------------------------+
//| Clock Widget Class                                               |
//+------------------------------------------------------------------+
class ClockWidget : public WidgetBase
{
private:
   string      m_timeLabel;
   string      m_sessionLabel;
   color       m_timeColor;
   color       m_sessionColor;
   int         m_fontSize;
   string      m_fontName;
   int         m_sessionSpacing;
   
   // Object names for chart objects
   string      m_timeObjectName;
   string      m_sessionObjectName;
   string      m_backgroundObjectName;

public:
            ClockWidget();
           ~ClockWidget();
   
   bool     Init(int x, int y, int width, int height);
   void     Update();
   void     Show();
   void     Hide();
   void     OnTick() { if(m_visible) Update(); }
   
   // Configuration
   void     SetColors(color timeColor, color sessionColor);
   void     SetFont(string fontName, int fontSize);
   void     SetSessionSpacing(int spacing);

private:
   void     CreateObjects();
   void     DeleteObjects();
   string   GetCurrentSession();
   string   FormatTime(datetime time);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
ClockWidget::ClockWidget() : WidgetBase("ClockWidget", 0, 0, 180, 60)
{
   m_timeColor = clrWhite;
   m_sessionColor = clrLightBlue;
   m_fontSize = 10;
   m_fontName = "Arial";
   m_sessionSpacing = 46;
   
   m_timeObjectName = "ClockWidget_Time";
   m_sessionObjectName = "ClockWidget_Session";
   m_backgroundObjectName = "ClockWidget_Background";
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
ClockWidget::~ClockWidget()
{
   DeleteObjects();
}

//+------------------------------------------------------------------+
//| Initialize Widget                                                |
//+------------------------------------------------------------------+
bool ClockWidget::Init(int x, int y, int width, int height)
{
   m_x = x;
   m_y = y;
   m_width = width;
   m_height = height;
   
   CreateObjects();
   Update();
   
   return true;
}

//+------------------------------------------------------------------+
//| Update Widget                                                    |
//+------------------------------------------------------------------+
void ClockWidget::Update()
{
   if(!m_visible) return;
   
   datetime currentTime = TimeCurrent();
   m_timeLabel = FormatTime(currentTime);
   m_sessionLabel = GetCurrentSession();
   
   // Update time label
   ObjectSetString(0, m_timeObjectName, OBJPROP_TEXT, m_timeLabel);
   ObjectSetString(0, m_timeObjectName, OBJPROP_FONT, m_fontName);
   ObjectSetInteger(0, m_timeObjectName, OBJPROP_FONTSIZE, m_fontSize);
   ObjectSetInteger(0, m_timeObjectName, OBJPROP_COLOR, m_timeColor);
   ObjectSetInteger(0, m_timeObjectName, OBJPROP_XDISTANCE, m_x + 10);
   ObjectSetInteger(0, m_timeObjectName, OBJPROP_YDISTANCE, m_y + 10);
   
   // Update session label
   ObjectSetString(0, m_sessionObjectName, OBJPROP_TEXT, m_sessionLabel);
   ObjectSetString(0, m_sessionObjectName, OBJPROP_FONT, m_fontName);
   ObjectSetInteger(0, m_sessionObjectName, OBJPROP_FONTSIZE, m_fontSize - 2);
   ObjectSetInteger(0, m_sessionObjectName, OBJPROP_COLOR, m_sessionColor);
   ObjectSetInteger(0, m_sessionObjectName, OBJPROP_XDISTANCE, m_x + 10);
   ObjectSetInteger(0, m_sessionObjectName, OBJPROP_YDISTANCE, m_y + m_sessionSpacing);
}

//+------------------------------------------------------------------+
//| Show Widget                                                      |
//+------------------------------------------------------------------+
void ClockWidget::Show()
{
   WidgetBase::Show();
   
   ObjectSetInteger(0, m_backgroundObjectName, OBJPROP_TIMEFRAMES, OBJ_ALL_PERIODS);
   ObjectSetInteger(0, m_timeObjectName, OBJPROP_TIMEFRAMES, OBJ_ALL_PERIODS);
   ObjectSetInteger(0, m_sessionObjectName, OBJPROP_TIMEFRAMES, OBJ_ALL_PERIODS);
   
   ChartRedraw();
}

//+------------------------------------------------------------------+
//| Hide Widget                                                      |
//+------------------------------------------------------------------+
void ClockWidget::Hide()
{
   WidgetBase::Hide();
   
   ObjectSetInteger(0, m_backgroundObjectName, OBJPROP_TIMEFRAMES, OBJ_NO_PERIODS);
   ObjectSetInteger(0, m_timeObjectName, OBJPROP_TIMEFRAMES, OBJ_NO_PERIODS);
   ObjectSetInteger(0, m_sessionObjectName, OBJPROP_TIMEFRAMES, OBJ_NO_PERIODS);
   
   ChartRedraw();
}

//+------------------------------------------------------------------+
//| Create Chart Objects                                             |
//+------------------------------------------------------------------+
void ClockWidget::CreateObjects()
{
   // Create background rectangle
   ObjectCreate(0, m_backgroundObjectName, OBJ_RECTANGLE_LABEL, 0, 0, 0);
   ObjectSetInteger(0, m_backgroundObjectName, OBJPROP_CORNER, CORNER_LEFT_UPPER);
   ObjectSetInteger(0, m_backgroundObjectName, OBJPROP_XDISTANCE, m_x);
   ObjectSetInteger(0, m_backgroundObjectName, OBJPROP_YDISTANCE, m_y);
   ObjectSetInteger(0, m_backgroundObjectName, OBJPROP_XSIZE, m_width);
   ObjectSetInteger(0, m_backgroundObjectName, OBJPROP_YSIZE, m_height);
   ObjectSetInteger(0, m_backgroundObjectName, OBJPROP_BGCOLOR, C'25,25,25');
   ObjectSetInteger(0, m_backgroundObjectName, OBJPROP_BORDER_COLOR, C'50,50,50');
   ObjectSetInteger(0, m_backgroundObjectName, OBJPROP_BORDER_TYPE, BORDER_FLAT);
   ObjectSetInteger(0, m_backgroundObjectName, OBJPROP_WIDTH, 1);
   
   // Create time label
   ObjectCreate(0, m_timeObjectName, OBJ_LABEL, 0, 0, 0);
   ObjectSetInteger(0, m_timeObjectName, OBJPROP_CORNER, CORNER_LEFT_UPPER);
   
   // Create session label
   ObjectCreate(0, m_sessionObjectName, OBJ_LABEL, 0, 0, 0);
   ObjectSetInteger(0, m_sessionObjectName, OBJPROP_CORNER, CORNER_LEFT_UPPER);
}

//+------------------------------------------------------------------+
//| Delete Chart Objects                                             |
//+------------------------------------------------------------------+
void ClockWidget::DeleteObjects()
{
   ObjectDelete(0, m_backgroundObjectName);
   ObjectDelete(0, m_timeObjectName);
   ObjectDelete(0, m_sessionObjectName);
}

//+------------------------------------------------------------------+
//| Get Current Trading Session                                      |
//+------------------------------------------------------------------+
string ClockWidget::GetCurrentSession()
{
   MqlDateTime dt;
   TimeToStruct(TimeCurrent(), dt);
   
   int hour = dt.hour;
   
   // Trading sessions (approximate, adjust for your timezone)
   if(hour >= 22 || hour < 8)
      return "Asian Session";
   else if(hour >= 8 && hour < 16)
      return "London Session";
   else if(hour >= 16 && hour < 22)
      return "New York Session";
   else
      return "Market Closed";
}

//+------------------------------------------------------------------+
//| Format Time String                                               |
//+------------------------------------------------------------------+
string ClockWidget::FormatTime(datetime time)
{
   return TimeToString(time, TIME_MINUTES);
}

//+------------------------------------------------------------------+
//| Set Colors                                                       |
//+------------------------------------------------------------------+
void ClockWidget::SetColors(color timeColor, color sessionColor)
{
   m_timeColor = timeColor;
   m_sessionColor = sessionColor;
}

//+------------------------------------------------------------------+
//| Set Font                                                         |
//+------------------------------------------------------------------+
void ClockWidget::SetFont(string fontName, int fontSize)
{
   m_fontName = fontName;
   m_fontSize = fontSize;
}

//+------------------------------------------------------------------+
//| Set Session Spacing                                              |
//+------------------------------------------------------------------+
void ClockWidget::SetSessionSpacing(int spacing)
{
   m_sessionSpacing = spacing;
}

#endif // __CLOCKWIDGET_MQH__
