//+------------------------------------------------------------------+
//|                                               ChartWidget.mqh    |
//|                                    Modern Dashboard Library v1.0 |
//+------------------------------------------------------------------+
#ifndef __CHARTWIDGET_MQH__
#define __CHARTWIDGET_MQH__

#include "WidgetBase.mqh"

//+------------------------------------------------------------------+
//| Chart Widget Class                                               |
//+------------------------------------------------------------------+
class ChartWidget : public WidgetBase
{
private:
   // Price data
   double      m_currentPrice;
   double      m_dailyHigh;
   double      m_dailyLow;
   double      m_dailyOpen;
   double      m_spread;
   
   // Display properties
   color       m_priceColor;
   color       m_positiveColor;
   color       m_negativeColor;
   color       m_neutralColor;
   int         m_fontSize;
   string      m_fontName;
   
   // Object names
   string      m_backgroundObjectName;
   string      m_priceObjectName;
   string      m_highLowObjectName;
   string      m_spreadObjectName;
   string      m_changeObjectName;

public:
            ChartWidget();
           ~ChartWidget();
   
   bool     Init(int x, int y, int width, int height);
   void     Update();
   void     Show();
   void     Hide();
   void     OnTick();
   void     OnChartEvent(const int id, const long& lparam, const double& dparam, const string& sparam);
   
   // Configuration
   void     SetColors(color positive, color negative, color neutral);
   void     SetFont(string fontName, int fontSize);

private:
   void     CreateObjects();
   void     DeleteObjects();
   void     UpdatePriceData();
   string   FormatPrice(double price);
   color    GetPriceChangeColor(double change);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
ChartWidget::ChartWidget() : WidgetBase("ChartWidget", 0, 0, 380, 200)
{
   m_currentPrice = 0.0;
   m_dailyHigh = 0.0;  
   m_dailyLow = 0.0;
   m_dailyOpen = 0.0;
   m_spread = 0.0;
   
   m_priceColor = clrWhite;
   m_positiveColor = clrLime;
   m_negativeColor = clrRed;
   m_neutralColor = clrGray;
   m_fontSize = 11;
   m_fontName = "Arial";
   
   m_backgroundObjectName = "ChartWidget_Background";
   m_priceObjectName = "ChartWidget_Price";
   m_highLowObjectName = "ChartWidget_HighLow";
   m_spreadObjectName = "ChartWidget_Spread";
   m_changeObjectName = "ChartWidget_Change";
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
ChartWidget::~ChartWidget()
{
   DeleteObjects();
}

//+------------------------------------------------------------------+
//| Initialize Widget                                                |
//+------------------------------------------------------------------+
bool ChartWidget::Init(int x, int y, int width, int height)
{
   m_x = x;
   m_y = y;
   m_width = width;
   m_height = height;
   
   CreateObjects();
   UpdatePriceData();
   Update();
   
   return true;
}

//+------------------------------------------------------------------+
//| Update Widget                                                    |
//+------------------------------------------------------------------+
void ChartWidget::Update()
{
   if(!m_visible) return;
   
   UpdatePriceData();
   
   // Calculate daily change
   double dailyChange = m_currentPrice - m_dailyOpen;
   double dailyChangePercent = (m_dailyOpen != 0.0) ? (dailyChange / m_dailyOpen) * 100.0 : 0.0;
   
   // Update current price
   string priceText = "Price: " + FormatPrice(m_currentPrice);
   ObjectSetString(0, m_priceObjectName, OBJPROP_TEXT, priceText);
   ObjectSetString(0, m_priceObjectName, OBJPROP_FONT, m_fontName);
   ObjectSetInteger(0, m_priceObjectName, OBJPROP_FONTSIZE, m_fontSize + 2);
   ObjectSetInteger(0, m_priceObjectName, OBJPROP_COLOR, m_priceColor);
   ObjectSetInteger(0, m_priceObjectName, OBJPROP_XDISTANCE, m_x + 15);
   ObjectSetInteger(0, m_priceObjectName, OBJPROP_YDISTANCE, m_y + 15);
   
   // Update high/low
   string highLowText = StringFormat("H: %s  L: %s", FormatPrice(m_dailyHigh), FormatPrice(m_dailyLow));
   ObjectSetString(0, m_highLowObjectName, OBJPROP_TEXT, highLowText);
   ObjectSetString(0, m_highLowObjectName, OBJPROP_FONT, m_fontName);
   ObjectSetInteger(0, m_highLowObjectName, OBJPROP_FONTSIZE, m_fontSize);
   ObjectSetInteger(0, m_highLowObjectName, OBJPROP_COLOR, m_neutralColor);
   ObjectSetInteger(0, m_highLowObjectName, OBJPROP_XDISTANCE, m_x + 15);
   ObjectSetInteger(0, m_highLowObjectName, OBJPROP_YDISTANCE, m_y + 40);
   
   // Update spread
   double spreadPips = (_Point != 0.0) ? m_spread / _Point : 0.0;
   if(_Digits == 5 || _Digits == 3) spreadPips /= 10.0;
   string spreadText = StringFormat("Spread: %.1f pips", spreadPips);
   ObjectSetString(0, m_spreadObjectName, OBJPROP_TEXT, spreadText);
   ObjectSetString(0, m_spreadObjectName, OBJPROP_FONT, m_fontName);
   ObjectSetInteger(0, m_spreadObjectName, OBJPROP_FONTSIZE, m_fontSize);
   ObjectSetInteger(0, m_spreadObjectName, OBJPROP_COLOR, m_neutralColor);
   ObjectSetInteger(0, m_spreadObjectName, OBJPROP_XDISTANCE, m_x + 15);
   ObjectSetInteger(0, m_spreadObjectName, OBJPROP_YDISTANCE, m_y + 65);
   
   // Update daily change
   string changeText = StringFormat("Change: %+.2f (%.2f%%)", dailyChange, dailyChangePercent);
   color changeColor = GetPriceChangeColor(dailyChange);
   ObjectSetString(0, m_changeObjectName, OBJPROP_TEXT, changeText);
   ObjectSetString(0, m_changeObjectName, OBJPROP_FONT, m_fontName);
   ObjectSetInteger(0, m_changeObjectName, OBJPROP_FONTSIZE, m_fontSize);
   ObjectSetInteger(0, m_changeObjectName, OBJPROP_COLOR, changeColor);
   ObjectSetInteger(0, m_changeObjectName, OBJPROP_XDISTANCE, m_x + 15);
   ObjectSetInteger(0, m_changeObjectName, OBJPROP_YDISTANCE, m_y + 90);
}

//+------------------------------------------------------------------+
//| Show Widget                                                      |
//+------------------------------------------------------------------+
void ChartWidget::Show()
{
   WidgetBase::Show();
   
   ObjectSetInteger(0, m_backgroundObjectName, OBJPROP_TIMEFRAMES, OBJ_ALL_PERIODS);
   ObjectSetInteger(0, m_priceObjectName, OBJPROP_TIMEFRAMES, OBJ_ALL_PERIODS);
   ObjectSetInteger(0, m_highLowObjectName, OBJPROP_TIMEFRAMES, OBJ_ALL_PERIODS);
   ObjectSetInteger(0, m_spreadObjectName, OBJPROP_TIMEFRAMES, OBJ_ALL_PERIODS);
   ObjectSetInteger(0, m_changeObjectName, OBJPROP_TIMEFRAMES, OBJ_ALL_PERIODS);
   
   ChartRedraw();
}

//+------------------------------------------------------------------+
//| Hide Widget                                                      |
//+------------------------------------------------------------------+
void ChartWidget::Hide()
{
   WidgetBase::Hide();
   
   ObjectSetInteger(0, m_backgroundObjectName, OBJPROP_TIMEFRAMES, OBJ_NO_PERIODS);
   ObjectSetInteger(0, m_priceObjectName, OBJPROP_TIMEFRAMES, OBJ_NO_PERIODS);
   ObjectSetInteger(0, m_highLowObjectName, OBJPROP_TIMEFRAMES, OBJ_NO_PERIODS);
   ObjectSetInteger(0, m_spreadObjectName, OBJPROP_TIMEFRAMES, OBJ_NO_PERIODS);
   ObjectSetInteger(0, m_changeObjectName, OBJPROP_TIMEFRAMES, OBJ_NO_PERIODS);
   
   ChartRedraw();
}

//+------------------------------------------------------------------+
//| On Tick Event                                                    |
//+------------------------------------------------------------------+
void ChartWidget::OnTick()
{
   if(m_visible)
      Update();
}

//+------------------------------------------------------------------+
//| Chart Event Handler                                              |
//+------------------------------------------------------------------+
void ChartWidget::OnChartEvent(const int id, const long& lparam, const double& dparam, const string& sparam)
{
   // Handle mouse clicks on the widget for potential interactions
   if(id == CHARTEVENT_CLICK)
   {
      int clickX = (int)lparam;
      int clickY = (int)dparam;
      
      // Check if click is within widget bounds
      if(clickX >= m_x && clickX <= m_x + m_width &&
         clickY >= m_y && clickY <= m_y + m_height)
      {
         // Widget clicked - could trigger additional functionality
         Print("ChartWidget clicked at: ", clickX, ", ", clickY);
      }
   }
}

//+------------------------------------------------------------------+
//| Create Chart Objects                                             |
//+------------------------------------------------------------------+
void ChartWidget::CreateObjects()
{
   // Create background rectangle
   ObjectCreate(0, m_backgroundObjectName, OBJ_RECTANGLE_LABEL, 0, 0, 0);
   ObjectSetInteger(0, m_backgroundObjectName, OBJPROP_CORNER, CORNER_LEFT_UPPER);
   ObjectSetInteger(0, m_backgroundObjectName, OBJPROP_XDISTANCE, m_x);
   ObjectSetInteger(0, m_backgroundObjectName, OBJPROP_YDISTANCE, m_y);
   ObjectSetInteger(0, m_backgroundObjectName, OBJPROP_XSIZE, m_width);
   ObjectSetInteger(0, m_backgroundObjectName, OBJPROP_YSIZE, m_height);
   ObjectSetInteger(0, m_backgroundObjectName, OBJPROP_BGCOLOR, C'30,30,30');
   ObjectSetInteger(0, m_backgroundObjectName, OBJPROP_BORDER_COLOR, C'60,60,60');
   ObjectSetInteger(0, m_backgroundObjectName, OBJPROP_BORDER_TYPE, BORDER_FLAT);
   ObjectSetInteger(0, m_backgroundObjectName, OBJPROP_WIDTH, 1);
   
   // Create price label
   ObjectCreate(0, m_priceObjectName, OBJ_LABEL, 0, 0, 0);
   ObjectSetInteger(0, m_priceObjectName, OBJPROP_CORNER, CORNER_LEFT_UPPER);
   
   // Create high/low label
   ObjectCreate(0, m_highLowObjectName, OBJ_LABEL, 0, 0, 0);
   ObjectSetInteger(0, m_highLowObjectName, OBJPROP_CORNER, CORNER_LEFT_UPPER);
   
   // Create spread label
   ObjectCreate(0, m_spreadObjectName, OBJ_LABEL, 0, 0, 0);
   ObjectSetInteger(0, m_spreadObjectName, OBJPROP_CORNER, CORNER_LEFT_UPPER);
   
   // Create change label
   ObjectCreate(0, m_changeObjectName, OBJ_LABEL, 0, 0, 0);
   ObjectSetInteger(0, m_changeObjectName, OBJPROP_CORNER, CORNER_LEFT_UPPER);
}

//+------------------------------------------------------------------+
//| Delete Chart Objects                                             |
//+------------------------------------------------------------------+
void ChartWidget::DeleteObjects()
{
   ObjectDelete(0, m_backgroundObjectName);
   ObjectDelete(0, m_priceObjectName);
   ObjectDelete(0, m_highLowObjectName);
   ObjectDelete(0, m_spreadObjectName);
   ObjectDelete(0, m_changeObjectName);
}

//+------------------------------------------------------------------+
//| Update Price Data                                                |
//+------------------------------------------------------------------+
void ChartWidget::UpdatePriceData()
{
   m_currentPrice = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   
   // Get daily OHLC data
   double high[], low[], open[];
   ArrayResize(high, 1);
   ArrayResize(low, 1);
   ArrayResize(open, 1);
   
   if(CopyHigh(_Symbol, PERIOD_D1, 0, 1, high) > 0)
      m_dailyHigh = high[0];
   
   if(CopyLow(_Symbol, PERIOD_D1, 0, 1, low) > 0)
      m_dailyLow = low[0];
      
   if(CopyOpen(_Symbol, PERIOD_D1, 0, 1, open) > 0)
      m_dailyOpen = open[0];
   
   // Calculate spread
   double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);  
   double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   m_spread = ask - bid;
}

//+------------------------------------------------------------------+
//| Format Price String                                              |
//+------------------------------------------------------------------+
string ChartWidget::FormatPrice(double price)
{
   int digits = (int)SymbolInfoInteger(_Symbol, SYMBOL_DIGITS);
   return DoubleToString(price, digits);
}

//+------------------------------------------------------------------+
//| Get Price Change Color                                           |
//+------------------------------------------------------------------+
color ChartWidget::GetPriceChangeColor(double change)
{
   if(change > 0.0)
      return m_positiveColor;
   else if(change < 0.0)
      return m_negativeColor;
   else
      return m_neutralColor;
}

//+------------------------------------------------------------------+
//| Set Colors                                                       |
//+------------------------------------------------------------------+
void ChartWidget::SetColors(color positive, color negative, color neutral)
{
   m_positiveColor = positive;
   m_negativeColor = negative;
   m_neutralColor = neutral;
}

//+------------------------------------------------------------------+
//| Set Font                                                         |
//+------------------------------------------------------------------+
void ChartWidget::SetFont(string fontName, int fontSize)
{
   m_fontName = fontName;
   m_fontSize = fontSize;
}

#endif // __CHARTWIDGET_MQH__
