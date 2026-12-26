* Voltage-mode PWM with complementary delay chains and rail clamps
* Adapted from pinned Git sources. See docs/git-circuits.md.
.subckt git_hd_pwm out vdd vss
Vramp ramp vss PULSE(0 1 0 97n 2.99n 0.01n 100n)
Ectrl cmd vss vol='0.5+gainfb*(0.5-v(out)/vd)'
Ehigh hp vss vol='0.5*v(vdd)*(1+tanh(32*(v(ramp)-v(cmd)+0.02)))'
Elow ln vss vol='0.5*v(vdd)*(1+tanh(32*(v(ramp)-v(cmd)-0.02)))'
${prefix}h4_0 h4_6 h4_7 vdd vdd ${pmos} ${highw}
${prefix}h4_1 vdd h4_8 h4_7 vdd ${pmos} ${highw}
${prefix}h4_2 vdd h4_6 hpd vdd ${pmos} ${highw}
${prefix}h4_3 h4_8 hp vdd vdd ${pmos} ${highw}
${prefix}h4_4 h4_6 h4_7 vss vss ${nmos} ${loww}
${prefix}h4_5 vss h4_8 h4_7 vss ${nmos} ${loww}
${prefix}h4_6 vss h4_6 hpd vss ${nmos} ${loww}
${prefix}h4_7 h4_8 hp vss vss ${nmos} ${loww}
${prefix}h12_0 vss h12_6 gp vss ${nmos} ${loww}
${prefix}h12_1 h12_6 hpd vdd vdd ${pmos} ${highw}
${prefix}h12_2 h12_6 hpd vss vss ${nmos} ${loww}
${prefix}h12_3 vdd h12_6 gp vdd ${pmos} ${highw}
${prefix}h16_0 h16_6 h16_7 vdd vdd ${pmos} ${highw}
${prefix}h16_1 vdd h16_8 h16_7 vdd ${pmos} ${highw}
${prefix}h16_2 vdd h16_6 lnd vdd ${pmos} ${highw}
${prefix}h16_3 h16_8 ln vdd vdd ${pmos} ${highw}
${prefix}h16_4 h16_6 h16_7 vss vss ${nmos} ${loww}
${prefix}h16_5 vss h16_8 h16_7 vss ${nmos} ${loww}
${prefix}h16_6 vss h16_6 lnd vss ${nmos} ${loww}
${prefix}h16_7 h16_8 ln vss vss ${nmos} ${loww}
${prefix}h24_0 vss h24_6 gn vss ${nmos} ${loww}
${prefix}h24_1 h24_6 lnd vdd vdd ${pmos} ${highw}
${prefix}h24_2 h24_6 lnd vss vss ${nmos} ${loww}
${prefix}h24_3 vdd h24_6 gn vdd ${pmos} ${highw}
${prefix}1 sw gp vdd vdd ${pmos} ${highw} M=32
${prefix}2 sw gn vss vss ${nmos} ${loww} M=32
* Idealized external rail clamps with 5 ohm forward slope and switch-node capacitance.
Glow sw vss cur='min(0,v(sw,vss))/5'
Ghigh sw vdd cur='max(0,v(sw,vdd))/5'
Csw sw vss 1p
Lfilter sw mid 'luh*1u'
Resr mid out 10
Cfilter out vss 'cpf*1p'
.ends git_hd_pwm
