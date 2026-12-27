* AnalogGym, gym_fe_17. See docs/source-audit.md.
.subckt gap_gym_fe_17 vdd vout1 vss
${prefix}1 vss vss n3 vdd ${pmos} ${mir}
${prefix}2 n3 n5 vdd vdd ${pmos} ${mir}
${prefix}3 n4 n5 vdd vdd ${pmos} ${mir}
${prefix}4 n4 vout1 vss vss ${nmos} ${width}
${prefix}5 vout1 vout1 vss vss ${nmos} ${width}
${prefix}6 n3 vss vout1 vss ${nmos} ${width}
.ends gap_gym_fe_17
