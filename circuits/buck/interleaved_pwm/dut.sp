* Parallel half bridges offset by half a switching period, shared output capacitor.
.subckt interleaved_pwm out vdd vss
Vramp ramp vss PULSE(0 1 0 97n 2.99n 0.01n 100n)
Ectrl cmd vss vol='0.5+gainfb*(0.5-v(out)/vd)'
Vb rampb vss PULSE(0 1 50n 97n 2.99n 0.01n 100n)
Ehigh gp vss vol='0.5*v(vdd)*(1+tanh(32*(v(ramp)-v(cmd)+0.02)))'
Elow gn vss vol='0.5*v(vdd)*(1+tanh(32*(v(ramp)-v(cmd)-0.02)))'
${prefix}1 sw gp vdd vdd ${pmos} ${highw} M=16
${prefix}2 sw gn vss vss ${nmos} ${loww} M=16
* Idealized external rail clamps with 5 ohm forward slope and switch-node capacitance.
Glow sw vss cur='min(0,v(sw,vss))/5'
Ghigh sw vdd cur='max(0,v(sw,vdd))/5'
Csw sw vss 1p
Lfilter sw mid 'luh*1u'
Resr mid out 10
Ehighb gpb vss vol='0.5*v(vdd)*(1+tanh(32*(v(rampb)-v(cmd)+0.02)))'
Elowb gnb vss vol='0.5*v(vdd)*(1+tanh(32*(v(rampb)-v(cmd)-0.02)))'
${prefix}3 swb gpb vdd vdd ${pmos} ${highw} M=16
${prefix}4 swb gnb vss vss ${nmos} ${loww} M=16
* Idealized external rail clamps with 5 ohm forward slope and switch-node capacitance.
Glowb swb vss cur='min(0,v(swb,vss))/5'
Ghighb swb vdd cur='max(0,v(swb,vdd))/5'
Cswb swb vss 1p
Lfilterb swb midb 'luh*1u'
Resrb midb out 10
Cfilter out vss 'cpf*1p'
.ends interleaved_pwm
