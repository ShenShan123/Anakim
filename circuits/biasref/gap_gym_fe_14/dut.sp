* AnalogGym, gym_fe_14. See docs/source-audit.md.
.subckt gap_gym_fe_14 vdd vout1 vss
${prefix}1 n3 n3 vss vss ${nmos} ${width}
${prefix}2 vout1 vout1 vss vss ${nmos} ${width}
${prefix}3 vout1 vdd vdd vdd ${pmos} ${mir}
${prefix}4 n3 vout1 vout1 vdd ${pmos} ${mir}
.ends gap_gym_fe_14
