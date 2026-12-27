* AnalogGym, gym_fe_21. See docs/source-audit.md.
.subckt gap_gym_fe_21 vdd vout1 vss
${prefix}1 n5 n4 vss vss ${nmos} ${width}
${prefix}2 n4 n4 n5 vss ${nmos} ${width}
${prefix}3 n3 n4 n6 vss ${nmos} ${width}
${prefix}4 n6 n5 vss vss ${nmos} ${width}
${prefix}5 vout1 n3 vdd vdd ${pmos} ${mir}
${prefix}6 n4 n3 vdd vdd ${pmos} ${mir}
${prefix}7 n3 n3 vdd vdd ${pmos} ${mir}
.ends gap_gym_fe_21
