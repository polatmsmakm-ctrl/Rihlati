import cairocffi as c, math
N=1024; s=c.ImageSurface(c.FORMAT_RGB24,N,N); x=c.Context(s)
g=c.LinearGradient(0,0,N,N); g.add_color_stop_rgb(0,.04,.30,.68); g.add_color_stop_rgb(1,.01,.04,.15); x.set_source(g); x.paint()
x.set_line_width(2); x.set_source_rgba(.25,.82,1,.10)
for i in range(0,N,64): x.move_to(i,0); x.line_to(i,N); x.move_to(0,i); x.line_to(N,i)
x.stroke()
x.set_line_cap(c.LINE_CAP_ROUND); x.set_line_join(c.LINE_JOIN_ROUND)
# طريق الرحلة: يبدأ من نقطة ويوصل لعلامة >_ 
pts=[(170,850),(380,850),(500,730),(500,640)]
x.set_line_width(26); x.set_source_rgba(.25,.82,1,.55); x.move_to(*pts[0]); [x.line_to(*p) for p in pts[1:]]; x.stroke()
for p in ((854,190),): 
    x.move_to(524,384); 
x.new_path(); x.move_to(854,170); x.line_to(700,170); x.line_to(620,250); x.line_to(620,330); x.stroke()
for p in ((170,850),(854,170)):
    x.arc(*p,40,0,2*math.pi); x.set_source_rgb(.25,.82,1); x.fill()
    x.arc(*p,18,0,2*math.pi); x.set_source_rgb(.01,.06,.2); x.fill()
def rr(a,b,w,h,r):
    x.new_sub_path(); x.arc(a+w-r,b+r,r,-math.pi/2,0); x.arc(a+w-r,b+h-r,r,0,math.pi/2); x.arc(a+r,b+h-r,r,math.pi/2,math.pi); x.arc(a+r,b+r,r,math.pi,1.5*math.pi); x.close_path()
rr(222,320,580,330,56); x.set_source_rgb(.01,.05,.17); x.fill_preserve(); x.set_line_width(20); x.set_source_rgb(.25,.82,1); x.stroke()
x.set_source_rgb(1,1,1); x.set_line_width(46); x.move_to(340,410); x.line_to(430,485); x.line_to(340,560); x.stroke(); x.move_to(500,560); x.line_to(660,560); x.stroke()
s.write_to_png('Rihlati/Assets.xcassets/AppIcon.appiconset/icon.png')
