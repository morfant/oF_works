// oF 앱이 시작할 때 sclang 으로 실행하는 파일. 첫 번째 인자는 앱의 PID.
(
var appPid = thisProcess.argv[0];

(thisProcess.nowExecutingPath.dirname +/+ "engine.scd").load;

// startup.scd 가 띄우는 scope 창은 공연 화면을 위해 닫는다
s.waitForBoot({ { Window.closeAll }.defer(1) });

// 앱이 끝나면(강제 종료 포함) 서버와 sclang 도 끝낸다
if(appPid.notNil) {
	SystemClock.sched(1, {
		if("kill -0 %".format(appPid.asInteger).systemCmd == 0) {
			1
		} {
			s.quit(onComplete: { 0.exit });
			SystemClock.sched(3, { 0.exit }); // 서버가 응답하지 않을 때
			nil
		}
	});
};
)
