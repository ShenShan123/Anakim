* Two-section output filter with a damped second LC stage.
.subckt two_section out vdd vss
Vramp ramp vss PULSE(0 1 0 97n 2.99n 0.01n 100n)
Ectrl cmd vss vol='0.5+gainfb*(0.5-v(out)/vd)'
Ehigh gp vss vol='0.5*v(vdd)*(1+tanh(32*(v(ramp)-v(cmd)+0.02)))'
Elow gn vss vol='0.5*v(vdd)*(1+tanh(32*(v(ramp)-v(cmd)-0.02)))'
${prefix}1 sw gp vdd vdd ${pmos} ${highw} M=32
${prefix}2 sw gn vss vss ${nmos} ${loww} M=32
* Idealized external rail clamps with 5 ohm forward slope and switch-node capacitance.
Glow sw vss cur='min(0,v(sw,vss))/5'
Ghigh sw vdd cur='max(0,v(sw,vdd))/5'
Csw sw vss 1p
Lfilter sw mid 'luh*1u'
Resr mid tap 10
Cfirst tap vss 100p
Lpost tap last 5u
Rpost last out 50
Cfilter out vss 'cpf*1p'
.ends two_section
