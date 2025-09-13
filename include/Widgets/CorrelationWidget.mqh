//+------------------------------------------------------------------+
//|                                          CorrelationWidget.mqh  |
//|                                    Correlation Scanner v1.0      |
//+------------------------------------------------------------------+
#ifndef __CORRELATION_WIDGET_MQH__
#define __CORRELATION_WIDGET_MQH__

#include "WidgetBase.mqh"
#include "../Utils/CorrelationEngine.mqh"

//+------------------------------------------------------------------+
//| Correlation Widget Class                                         |
//+------------------------------------------------------------------+
class CorrelationWidget : public WidgetBase
{
private:
   CorrelationEngine* m_correlationEngine;
   TradeSignal       m_lastSignal;
   datetime          m_lastUpdate;
   
   // Display settings
   color             m_backgroundColor;
   color             m_textColor;
   color             m_positiveColor;
   color             m_negativeColor;
   color             m_signalColor;
   string            m_fontName;
   int               m_fontSize;
   int               m_titleSpacing;
   int               m_pairSpacing;

public:
                     CorrelationWidget();
                    ~CorrelationWidget();
   
   // Inherited from WidgetBase
   bool              Init(int x, int y, int width, int height) override;
   void              Update() override;
   void              Show() override;
   void              Hide() override;
   void              OnChartEvent(const int id, const long& lparam, const double& dparam, const string& sparam) override;
   
   // Correlation-specific methods
   void              SetCorrelationEngine(CorrelationEngine* engine) { m_correlationEngine = engine; }
   void              SetColors(color bg, color text, color positive, color negative, color signal);
   void              SetFont(string fontName, int fontSize);
   void              SetTitleSpacing(int spacing);
   void              SetPairSpacing(int spacing);
   TradeSignal       GetLastSignal() const { return m_lastSignal; }

private:
   void              CreateBackground();
   void              UpdateCorrelationDisplay();
   void              UpdateSignalDisplay();
   void              DrawCorrelationMatrix();
   string            GetObjectName(string suffix);
   void              DeleteAllObjects();
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CorrelationWidget::CorrelationWidget() : WidgetBase("CorrelationWidget", 0, 0, 400, 300)
{
   m_correlationEngine = NULL;
   m_lastSignal.Reset();
   m_lastUpdate = 0;
   
   // Default colors
   m_backgroundColor = C'25,25,25';
   m_textColor = clrWhite;
   m_positiveColor = clrLimeGreen;
   m_negativeColor = clrRed;
   m_signalColor = clrYellow;
   
   // Default font
   m_fontName = "Arial";
   m_fontSize = 9;
   m_titleSpacing = 45;
   m_pairSpacing = 16;
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CorrelationWidget::~CorrelationWidget()
{
   Hide();
}

//+------------------------------------------------------------------+
//| Initialize Widget                                                |
//+------------------------------------------------------------------+
bool CorrelationWidget::Init(int x, int y, int width, int height)
{
   m_x = x;
   m_y = y;
   m_width = width;
   m_height = height;
   
   CreateBackground();
   
   Print("CorrelationWidget initialized at (", x, ",", y, ") size: ", width, "x", height);
   return true;
}

//+------------------------------------------------------------------+
//| Update Widget                                                    |
//+------------------------------------------------------------------+
void CorrelationWidget::Update()
{
   if(!m_visible || m_correlationEngine == NULL)
      return;
   
   // Update correlation data
   if(m_correlationEngine.CalculateCorrelations())
   {
      // Find new signal
      TradeSignal newSignal = m_correlationEngine.FindBestSignal();
      if(newSignal.IsValid())
      {
         m_lastSignal = newSignal;
      }
      
      // Update display
      UpdateCorrelationDisplay();
      UpdateSignalDisplay();
      
      m_lastUpdate = TimeCurrent();
   }
}

//+------------------------------------------------------------------+
//| Show Widget                                                      |
//+------------------------------------------------------------------+
void CorrelationWidget::Show()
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
void CorrelationWidget::Hide()
{
   WidgetBase::Hide();
   DeleteAllObjects();
}

//+------------------------------------------------------------------+
//| Handle Chart Events                                              |
//+------------------------------------------------------------------+
void CorrelationWidget::OnChartEvent(const int id, const long& lparam, const double& dparam, const string& sparam)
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
//| Set Colors                                                       |
//+------------------------------------------------------------------+
void CorrelationWidget::SetColors(color bg, color text, color positive, color negative, color signal)
{
   m_backgroundColor = bg;
   m_textColor = text;
   m_positiveColor = positive;
   m_negativeColor = negative;
   m_signalColor = signal;
}

//+------------------------------------------------------------------+
//| Set Font                                                         |
//+------------------------------------------------------------------+
void CorrelationWidget::SetFont(string fontName, int fontSize)
{
   m_fontName = fontName;
   m_fontSize = fontSize;
}

//+------------------------------------------------------------------+
//| Set Title Spacing                                                |
//+------------------------------------------------------------------+
void CorrelationWidget::SetTitleSpacing(int spacing)
{
   m_titleSpacing = spacing;
}

//+------------------------------------------------------------------+
//| Set Pair Spacing                                                 |
//+------------------------------------------------------------------+
void CorrelationWidget::SetPairSpacing(int spacing)
{
   m_pairSpacing = spacing;
}

//+------------------------------------------------------------------+
//| Create Background                                                |
//+------------------------------------------------------------------+
void CorrelationWidget::CreateBackground()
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
//| Update Correlation Display                                       |
//+------------------------------------------------------------------+
void CorrelationWidget::UpdateCorrelationDisplay()
{
   if(m_correlationEngine == NULL)
      return;
   
   DrawCorrelationMatrix();
}

//+------------------------------------------------------------------+
//| Update Signal Display                                            |
//+------------------------------------------------------------------+
void CorrelationWidget::UpdateSignalDisplay()
{
   // Signal display moved to separate widget
}

//+------------------------------------------------------------------+
//| Draw Correlation Matrix                                          |
//+------------------------------------------------------------------+
void CorrelationWidget::DrawCorrelationMatrix()
{
   if(m_correlationEngine == NULL)
      return;
   
   // Title
   string titleObj = GetObjectName("Title");
   if(ObjectCreate(0, titleObj, OBJ_LABEL, 0, 0, 0))
   {
      ObjectSetInteger(0, titleObj, OBJPROP_XDISTANCE, m_x + 10);
      ObjectSetInteger(0, titleObj, OBJPROP_YDISTANCE, m_y + 10);
      ObjectSetString(0, titleObj, OBJPROP_TEXT, "Correlation Matrix");
      ObjectSetString(0, titleObj, OBJPROP_FONT, m_fontName);
      ObjectSetInteger(0, titleObj, OBJPROP_FONTSIZE, m_fontSize + 2);
      ObjectSetInteger(0, titleObj, OBJPROP_COLOR, m_textColor);
      ObjectSetInteger(0, titleObj, OBJPROP_CORNER, CORNER_LEFT_UPPER);
      ObjectSetInteger(0, titleObj, OBJPROP_ANCHOR, ANCHOR_LEFT_UPPER);
   }
   
   // Display base correlations
   int yOffset = m_titleSpacing;
   int maxDisplay = MathMin(7, m_correlationEngine.GetBaseCorrelationCount()); // Limit to 7 pairs
   
   for(int i = 0; i < maxDisplay; i++)
   {
      CorrelationPair pair;
      if(m_correlationEngine.GetBaseCorrelation(i, pair))
      {
         string corrObj = GetObjectName("BaseCorr_" + IntegerToString(i));
         if(ObjectCreate(0, corrObj, OBJ_LABEL, 0, 0, 0))
         {
            string text = StringFormat("%s/%s: %.3f (%.1f%%, %.1f%%)",
                                     pair.symbol1, pair.symbol2, pair.correlation,
                                     pair.priceChange1, pair.priceChange2);
            
            color textColor = (pair.correlation > 0) ? m_positiveColor : m_negativeColor;
            
            ObjectSetInteger(0, corrObj, OBJPROP_XDISTANCE, m_x + 10);
            ObjectSetInteger(0, corrObj, OBJPROP_YDISTANCE, m_y + yOffset);
            ObjectSetString(0, corrObj, OBJPROP_TEXT, text);
            ObjectSetString(0, corrObj, OBJPROP_FONT, m_fontName);
            ObjectSetInteger(0, corrObj, OBJPROP_FONTSIZE, m_fontSize - 1);
            ObjectSetInteger(0, corrObj, OBJPROP_COLOR, textColor);
            ObjectSetInteger(0, corrObj, OBJPROP_CORNER, CORNER_LEFT_UPPER);
            ObjectSetInteger(0, corrObj, OBJPROP_ANCHOR, ANCHOR_LEFT_UPPER);
         }
         yOffset += m_pairSpacing;
      }
   }
}



//+------------------------------------------------------------------+
//| Get Object Name                                                  |
//+------------------------------------------------------------------+
string CorrelationWidget::GetObjectName(string suffix)
{
   return m_name + "_" + suffix;
}

//+------------------------------------------------------------------+
//| Delete All Objects                                               |
//+------------------------------------------------------------------+
void CorrelationWidget::DeleteAllObjects()
{
   ObjectsDeleteAll(0, m_name + "_");
}

#endif // __CORRELATION_WIDGET_MQH__