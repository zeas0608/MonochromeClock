import SwiftUI
import UIKit

@main
struct MonochromeClockApp: App {
    var body: some Scene {
        WindowGroup { ClockView().preferredColorScheme(.dark) }
    }
}
struct ClockView: View {
    @Environment(\.scenePhase) private var scenePhase
    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
            Canvas { context, size in
                let c = CGPoint(x: size.width/2, y: size.height/2)
                let u = min(size.width,size.height)
                context.fill(Path(CGRect(origin: .zero,size:size)), with:.color(.black))
                func point(_ a: Double,_ d: CGFloat) -> CGPoint {
                    CGPoint(x:c.x+CGFloat(sin(a))*d,y:c.y-CGFloat(cos(a))*d)
                }
                func bar(_ a: Double,_ inner: CGFloat,_ outer: CGFloat,_ width: CGFloat) -> Path {
                    let p = point(a,inner), q = point(a,outer)
                    let dx = CGFloat(cos(a))*width/2, dy = CGFloat(sin(a))*width/2
                    var path = Path()
                    path.move(to:CGPoint(x:p.x+dx,y:p.y+dy))
                    path.addLine(to:CGPoint(x:q.x+dx,y:q.y+dy))
                    path.addLine(to:CGPoint(x:q.x-dx,y:q.y-dy))
                    path.addLine(to:CGPoint(x:p.x-dx,y:p.y-dy))
                    path.closeSubpath()
                    return path
                }
                func circle(_ r: CGFloat) -> Path {
                    Path(ellipseIn:CGRect(x:c.x-r,y:c.y-r,width:r*2,height:r*2))
                }
                for i in 0..<12 {
                    context.fill(bar(Double(i)*Double.pi/6,u*0.379,u*0.430,u*0.033),with:.color(.white))
                }
                let t = Calendar.autoupdatingCurrent.dateComponents([.hour,.minute,.second,.nanosecond],from:timeline.date)
                let s = Double(t.second ?? 0)+Double(t.nanosecond ?? 0)/1_000_000_000
                let m = Double(t.minute ?? 0)+s/60
                let h = Double((t.hour ?? 0)%12)+m/60
                context.fill(bar(h*Double.pi/6,0,u*0.220,u*0.033),with:.color(.white))
                context.fill(bar(m*Double.pi/30,0,u*0.300,u*0.033),with:.color(.white))
                context.fill(circle(u*0.033),with:.color(.white))
                var second = Path()
                second.move(to:point(s*Double.pi/30,-u*0.060))
                second.addLine(to:point(s*Double.pi/30,u*0.370))
                var layer = context
                layer.addFilter(.shadow(color:.black.opacity(0.36),radius:u*0.003))
                layer.stroke(second,with:.color(.white),style:StrokeStyle(lineWidth:u*0.0055,lineCap:.round))
                layer.fill(circle(u*0.013),with:.color(.white))
            }
            .accessibilityLabel(Text(timeline.date,style:.time))
        }
        .background(Color.black)
        .ignoresSafeArea()
        .statusBarHidden(true)
        .persistentSystemOverlays(.hidden)
        .onAppear { UIApplication.shared.isIdleTimerDisabled = true }
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
        .onChange(of:scenePhase) { phase in UIApplication.shared.isIdleTimerDisabled = phase == .active }
    }
}
