//+------------------------------------------------------------------+
//|                                                WidgetBase.mqh    |
//|                                    Modern Dashboard Library v1.0 |
//+------------------------------------------------------------------+
#ifndef __WIDGETBASE_MQH__
#define __WIDGETBASE_MQH__

//+------------------------------------------------------------------+
//| Base Widget Class                                                |
//+------------------------------------------------------------------+
class WidgetBase
{
protected:
   string      m_name;
   int         m_x;
   int         m_y;
   int         m_width;
   int         m_height;
   bool        m_visible;

public:
            WidgetBase(string name, int x, int y, int width, int height);
   virtual ~WidgetBase() {}
   
   virtual bool Init(int x, int y, int width, int height) = 0;
   virtual void Show();
   virtual void Hide();
   virtual void Update() = 0;
   virtual void OnChartEvent(const int id, const long& lparam, const double& dparam, const string& sparam) {}

   // Accessors
   string GetName() { return m_name; }
   bool   IsVisible() { return m_visible; }
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
WidgetBase::WidgetBase(string name, int x, int y, int width, int height)
{
   m_name = name;
   m_x = x;
   m_y = y;
   m_width = width;
   m_height = height;
   m_visible = false;
}

//+------------------------------------------------------------------+
//| Show Widget                                                      |
//+------------------------------------------------------------------+
void WidgetBase::Show()
{
   m_visible = true;
}

//+------------------------------------------------------------------+
//| Hide Widget                                                      |
//+------------------------------------------------------------------+
void WidgetBase::Hide()
{
   m_visible = false;
}

#endif // __WIDGETBASE_MQH__

