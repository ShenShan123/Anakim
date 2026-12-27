* AnalogGym, gym_fe_12. See docs/source-audit.md.
.subckt gap_gym_fe_12 vdd vout1 vss
${prefix}1 vout1 vout1 vss vss ${nmos} ${width}
${prefix}2 n3 n3 vss vss ${nmos} ${width}
${prefix}3 vout1 n3 n3 vdd ${pmos} ${mir}
${prefix}4 n3 vdd vdd vdd ${pmos} ${mir}
.ends gap_gym_fe_12
