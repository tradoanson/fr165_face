using Toybox.Application;
using Toybox.WatchUi;
using Toybox.Graphics;
using Toybox.System;
using Toybox.Time;
using Toybox.Time.Gregorian;
using Toybox.ActivityMonitor;
using Toybox.SensorHistory;
using Toybox.Weather;
using Toybox.Math;

class TraSonApp extends Application.AppBase {
 function initialize() { AppBase.initialize(); }
 function getInitialView() { return [new TraSonView()]; }
 function onSettingsChanged() { WatchUi.requestUpdate(); }
}
class TraSonView extends WatchUi.WatchFace {
 var sleeping = false;
 function initialize() { WatchFace.initialize(); }
 function onEnterSleep() { sleeping = true; WatchUi.requestUpdate(); }
 function onExitSleep() { sleeping = false; WatchUi.requestUpdate(); }
 function prop(k, fallback) { try { var v=Application.Properties.getValue(k); if(v!=null){return v;} } catch(e) {} return fallback; }
 function txt(dc,x,y,font,s,c) { dc.setColor(c,Graphics.COLOR_TRANSPARENT); dc.drawText(x,y,font,s,Graphics.TEXT_JUSTIFY_CENTER|Graphics.TEXT_JUSTIFY_VCENTER); }
 function line(dc,x,y,r1,r2,a,c,w) {
 dc.setColor(c,Graphics.COLOR_TRANSPARENT); dc.setPenWidth(w);
 dc.drawLine((x+Math.sin(a)*r1).toNumber(),(y-Math.cos(a)*r1).toNumber(),(x+Math.sin(a)*r2).toNumber(),(y-Math.cos(a)*r2).toNumber());
 }
 function value(id) {
 try {
 if(id==1){return System.getSystemStats().battery.format("%.0f")+"%";}
 if(id==0){var it=ActivityMonitor.getHeartRateHistory(1,true);var hr=it.next();if(hr!=null && hr.heartRate!=null && hr.heartRate>0){return hr.heartRate.toString();}}
 if(id==2 && Weather has :getCurrentConditions){var w=Weather.getCurrentConditions();if(w!=null && w.temperature!=null){return w.temperature.toString()+"°";}}
 if(id==4 && SensorHistory has :getBodyBatteryHistory){var b=SensorHistory.getBodyBatteryHistory({:period=>1});var s=b.next();if(s!=null && s.data!=null){return s.data.toString();}}
 if(id==8 && SensorHistory has :getStressHistory){var st=SensorHistory.getStressHistory({:period=>1});var ss=st.next();if(ss!=null && ss.data!=null){return ss.data.toString();}}
 if(id==3 || id==6 || id==7){var info=ActivityMonitor.getInfo();if(info!=null){if(id==3 && info.steps!=null){return info.steps.toString();}if(id==6 && info.calories!=null){return info.calories.toString();}if(id==7 && info.distance!=null){return (info.distance/100000.0).format("%.1f")+" km";}}}
 } catch(e) {} return "--";
 }
 function onUpdate(dc) {
 dc.setColor(Graphics.COLOR_BLACK,Graphics.COLOR_BLACK);dc.clear();
 var now=Time.now();var t=Gregorian.info(now,Time.FORMAT_SHORT);
 var clock=t.hour.format("%02d")+":"+t.min.format("%02d");
 var date=t.day.format("%02d")+"/"+t.month.format("%02d")+"/"+t.year.toString();
 if(sleeping){var shift=(t.min%3-1)*5; var dy=((t.min/3).toNumber()%3-1)*5;txt(dc,195+shift,165+dy,Graphics.FONT_TINY,date,0x555555);txt(dc,195+shift,205+dy,Graphics.FONT_NUMBER_MEDIUM,clock,0x777777);txt(dc,195+shift,245+dy,Graphics.FONT_TINY,value(1),0x555555);return;}
 var c=prop("textColor",0xffffff);var h=prop("handColor",0xffffff);
 if(prop("ticks",true)){for(var i=0;i<60;i+=1){line(dc,195,195,i%5==0?165:173,181,i*6*Math.PI/180,c,i%5==0?3:1);}}
 var days=["Chủ nhật","Thứ hai","Thứ ba","Thứ tư","Thứ năm","Thứ sáu","Thứ bảy"];
 txt(dc,195,51,Graphics.FONT_TINY,"TRÀ SƠN",c);txt(dc,195,72,Graphics.FONT_TINY,days[t.day_of_week-1],c);txt(dc,195,92,Graphics.FONT_TINY,date,c);
 txt(dc,195,128,Graphics.FONT_NUMBER_MEDIUM,clock,c);
 var labels=["NHỊP TIM","PIN ĐH","THỜI TIẾT","BƯỚC","BODY BATTERY","LỊCH","CALORIES","QUÃNG ĐƯỜNG","STRESS"];
 for(var j=0;j<6;j+=1){var id=prop("slot"+(j+1).toString(),j);if(id<0 || id>=labels.size()){id=j;}var x=j<3?85:305;var y=165+(j%3)*49;txt(dc,x,y,Graphics.FONT_XTINY,labels[id],c);txt(dc,x,y+20,Graphics.FONT_SMALL,value(id),c);}
 for(var k=0;k<12;k+=1){line(dc,195,210,49,55,k*Math.PI/6,c,2);}
 line(dc,195,210,0,38,(t.hour%12+t.min/60.0)*Math.PI/6,h,7);
 line(dc,195,210,0,51,t.min*Math.PI/30,h,4);
 dc.setColor(h,Graphics.COLOR_TRANSPARENT);dc.fillCircle(195,210,4);
 txt(dc,195,287,Graphics.FONT_TINY,"ÂM LỊCH",c);txt(dc,195,311,Graphics.FONT_SMALL,Lunar.label(now),c);
 }
}
