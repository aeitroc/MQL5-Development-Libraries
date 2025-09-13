//+------------------------------------------------------------------+
//|                                                    ATRWidget.mqh|
//|                                    Correlation Scanner v1.0      |
//+------------------------------------------------------------------+
#ifndef __ATR_WIDGET_MQH__
#define __ATR_WIDGET_MQH__

#include "WidgetBase.mqh"
#include "../Utils/Risk.mqh"

//+------------------------------------------------------------------+
//| ATR Display Widget Class                                         |
//+------------------------------------------------------------------+
class ATRWidget : public WidgetBase
{
private:
   CRiskManager*     m_riskManager;
   string            m_symbols[];
   int               m_symbolCount;
   datetime          m_lastUpdate;
   
   // Display settings
   color             m_backgroundColor;
   color             m_textColor;
   color             m_headerColor;
   color             m_valueColor;
   string            m_fontName;
   int               m_fontSize;
   int               m_titleSpacing;
   int               m_pairSpacing;

public:
                     ATRWidget();
                    ~ATRWidget();
   
   // Inherited from WidgetBase
   bool              Init(int x, int y, int width, int height) override;
   void              Update() override;
   void              Show() override;
   void              Hide() override;
   void              OnChartEvent(const int id, const long& lparam, const double& dparam, const string& sparam) override;
   
   // ATR-specific methods
   void              SetRiskManager(CRiskManager* riskManager) { m_riskManager = riskManager; }
   void              SetSymbols(string& symbols[], int count);
   void              SetColors(color bg, color text, color header, color value);
   void              SetFont(string fontName, int fontSize);
   void              SetTitleSpacing(int spacing);
   void              SetPairSpacing(int spacing);

private:
   void              CreateBackground();
   void              UpdateATRDisplay();
   void              DrawATRInfo();
   string            GetObjectName(string suffix);
   void              DeleteAllObjects();
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
ATRWidget::ATRWidget() : WidgetBase("ATRWidget", 0, 0, 300, 200)
{
   m_riskManager = NULL;
   m_symbolCount = 0;
   m_lastUpdate = 0;
   
   // Default colors
   m_backgroundColor = C'25,25,25';
   m_textColor = clrWhite;
   m_headerColor = clrYellow;
   m_valueColor = clrLimeGreen;
   
   // Default font
   m_fontName = "Arial";
   m_fontSize = 9;
   m_titleSpacing = 35;
   m_pairSpacing = 18;
   
   ArrayResize(m_symbols, 0);
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
ATRWidget::~ATRWidget()
{
   Hide();
}

//+------------------------------------------------------------------+
//| Initialize Widget                                                |
//+------------------------------------------------------------------+
bool ATRWidget::Init(int x, int y, int width, int height)
{
   m_x = x;
   m_y = y;
   m_width = width;
   m_height = height;
   
   CreateBackground();
   
   Print("ATRWidget initialized at (", x, ",", y, ") size: ", width, "x", height);
   return true;
}

//+------------------------------------------------------------------+
//| Update Widget                                                    |
//+------------------------------------------------------------------+
void ATRWidget::Update()
{
   if(!m_visible || m_riskManager == NULL)
      return;
   
   UpdateATRDisplay();
   m_lastUpdate = TimeCurrent();
}

//+------------------------------------------------------------------+
//| Show Widget                                                      |
//+------------------------------------------------------------------+
void ATRWidget::Show()
{
   WidgetBase::Show();
   
   if(m_visible)
   {
      CreateBackground();
      Update();
   }
}

//+------------------------------------------------------------------+
//| Hide Widget                                                      |
//+------------------------------------------------------------------+
void ATRWidget::Hide()
{
   WidgetBase::Hide();
   DeleteAllObjects();
}

//+------------------------------------------------------------------+
//| Handle Chart Events                                              |
//+------------------------------------------------------------------+
void ATRWidget::OnChartEvent(const int id, const long& lparam, const double& dparam, const string& sparam)
{
   // Handle mouse clicks for interaction
   if(id == CHARTEVENT_CLICK)
   {
      int clickX = (int)lparam;
      int clickY = (int)dparam;
      
      // Check if click is within widget bounds
      if(clickX >= m_x && clickX <= m_x + m_width &&
         clickY >= m_y && clickY <= m_y + m_height)
      {
         // Force update on click
         Update();
      }
   }
}

//+------------------------------------------------------------------+
//| Set Symbols                                                      |
//+------------------------------------------------------------------+
void ATRWidget::SetSymbols(string& symbols[], int count)
{
   ArrayResize(m_symbols, count);
   m_symbolCount = count;
   
   for(int i = 0; i < count; i++)
   {
      m_symbols[i] = symbols[i];
   }
}

//+------------------------------------------------------------------+
//| Set Colors                                                       |
//+------------------------------------------------------------------+
void ATRWidget::SetColors(color bg, color text, color header, color value)
{
   m_backgroundColor = bg;
   m_textColor = text;
   m_headerColor = header;
   m_valueColor = value;
}

//+------------------------------------------------------------------+
//| Set Font                                                         |
//+------------------------------------------------------------------+
void ATRWidget::SetFont(string fontName, int fontSize)
{
   m_fontName = fontName;
   m_fontSize = fontSize;
}

//+------------------------------------------------------------------+
//| Set Title Spacing                                                |
//+------------------------------------------------------------------+
void ATRWidget::SetTitleSpacing(int spacing)
{
   m_titleSpacing = spacing;
}

//+------------------------------------------------------------------+
//| Set Pair Spacing                                                 |
//+------------------------------------------------------------------+
void ATRWidget::SetPairSpacing(int spacing)
{
   m_pairSpacing = spacing;
}

//+------------------------------------------------------------------+
//| Create Background                                                |
//+------------------------------------------------------------------+
void ATRWidget::CreateBackground()
{
   string objName = GetObjectName("Background");
   
   if(ObjectCreate(0, objName, OBJ_RECTANGLE_LABEL, 0, 0, 0))
   {
      ObjectSetInteger(0, objName, OBJPROP_XDISTANCE, m_x);
      ObjectSetInteger(0, objName, OBJPROP_YDISTANCE, m_y);
      ObjectSetInteger(0, objName, OBJPROP_XSIZE, m_width);
      ObjectSetInteger(0, objName, OBJPROP_YSIZE, m_height);
      ObjectSetInteger(0, objName, OBJPROP_BGCOLOR, m_backgroundColor);
      ObjectSetInteger(0, objName, OBJPROP_BORDER_TYPE, BORDER_FLAT);
      ObjectSetInteger(0, objName, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, objName, OBJPROP_STYLE, STYLE_SOLID);
      ObjectSetInteger(0, objName, OBJPROP_WIDTH, 1);
      ObjectSetInteger(0, objName, OBJPROP_BACK, false);
      ObjectSetInteger(0, objName, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, objName, OBJPROP_SELECTED, false);
      ObjectSetInteger(0, objName, OBJPROP_HIDDEN, true);
   }
}

//+------------------------------------------------------------------+
//| Update ATR Display                                               |
//+------------------------------------------------------------------+
void ATRWidget::UpdateATRDisplay()
{
   if(m_riskManager == NULL)
      return;
   
   DrawATRInfo();
}

//+------------------------------------------------------------------+
//| Draw ATR Information                                             |
//+------------------------------------------------------------------+
void ATRWidget::DrawATRInfo()
{
   // Title
   string titleObj = GetObjectName("Title");
   if(ObjectCreate(0, titleObj, OBJ_LABEL, 0, 0, 0))
   {
      ObjectSetInteger(0, titleObj, OBJPROP_XDISTANCE, m_x + 10);
      ObjectSetInteger(0, titleObj, OBJPROP_YDISTANCE, m_y + 10);
      ObjectSetString(0, titleObj, OBJPROP_TEXT, "ATR Information");
      ObjectSetString(0, titleObj, OBJPROP_FONT, m_fontName);
      ObjectSetInteger(0, titleObj, OBJPROP_FONTSIZE, m_fontSize + 2);
      ObjectSetInteger(0, titleObj, OBJPROP_COLOR, m_headerColor);
      ObjectSetInteger(0, titleObj, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, titleObj, OBJPROP_ANCHOR, ANCHOR_LEFT_UPPER);
   }
   
   // Method description
   string methodObj = GetObjectName("Method");
   if(ObjectCreate(0, methodObj, OBJ_LABEL, 0, 0, 0))
   {
      ObjectSetInteger(0, methodObj, OBJPROP_XDISTANCE, m_x + 10);
      ObjectSetInteger(0, methodObj, OBJPROP_YDISTANCE, m_y + m_titleSpacing);
      ObjectSetString(0, methodObj, OBJPROP_TEXT, m_riskManager.GetMethodDescription());
      ObjectSetString(0, methodObj, OBJPROP_FONT, m_fontName);
      ObjectSetInteger(0, methodObj, OBJPROP_FONTSIZE, m_fontSize - 1);
      ObjectSetInteger(0, methodObj, OBJPROP_COLOR, m_textColor);
      ObjectSetInteger(0, methodObj, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, methodObj, OBJPROP_ANCHOR, ANCHOR_LEFT_UPPER);
   }
   
   // Display ATR values for symbols
   int yOffset = 65;
   int maxDisplay = MathMin(7, m_symbolCount);
   
   for(int i = 0; i < maxDisplay; i++)
   {
      double atr = m_riskManager.GetCurrentATR(m_symbols[i]);
      double slPoints = m_riskManager.GetATRStopLossPoints(m_symbols[i]);
      double tpPoints = m_riskManager.GetATRTakeProfitPoints(m_symbols[i]);
      
      string atrObj = GetObjectName("ATR_" + IntegerToString(i));
      if(ObjectCreate(0, atrObj, OBJ_LABEL, 0, 0, 0))
      {
         string text = StringFormat("%s ATR=%.4f SL=%.0fp TP=%.0fp",
                                   m_symbols[i], atr, slPoints, tpPoints);
         
         ObjectSetInteger(0, atrObj, OBJPROP_XDISTANCE, m_x + 5);
         ObjectSetInteger(0, atrObj, OBJPROP_YDISTANCE, m_y + yOffset);
         ObjectSetString(0, atrObj, OBJPROP_TEXT, text);
         ObjectSetString(0, atrObj, OBJPROP_FONT, m_fontName);
         ObjectSetInteger(0, atrObj, OBJPROP_FONTSIZE, m_fontSize - 2);
         ObjectSetInteger(0, atrObj, OBJPROP_COLOR, m_valueColor);
         ObjectSetInteger(0, atrObj, OBJPROP_CORNER, CORNER_LEFT_UPPER);
         ObjectSetInteger(0, atrObj, OBJPROP_ANCHOR, ANCHOR_LEFT_UPPER);
      }
      yOffset += m_pairSpacing;
   }
}

//+------------------------------------------------------------------+
//| Get Object Name                                                  |
//+------------------------------------------------------------------+
string ATRWidget::GetObjectName(string suffix)
{
   return m_name + "_" + suffix;
}

//+------------------------------------------------------------------+
//| Delete All Objects                                               |
//+------------------------------------------------------------------+
void ATRWidget::DeleteAllObjects()
{
   ObjectsDeleteAll(0, m_name + "_");
}

#endif // __ATR_WIDGET_MQH__