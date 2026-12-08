// 사운드 엔진은 engine.scd 에 있다.
(
"engine.scd".loadRelative;
)

// 아래는 한 줄씩 시험해 보는 용도
~voice.play
~voice.query

~ambi.play

a =Synth(\latooConv, [\buf, ~ambi])

Synth(\tick)
a = Synth(\blackholeVoice)
