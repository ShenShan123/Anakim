* AnalogGym, gym_fe_20. See docs/source-audit.md.
.subckt gap_gym_fe_20 vdd vout1 vss
${prefix}1 n3 vout1 vout1 vss ${nmos} ${width}
${prefix}2 vdd n3 n3 vss ${nmos} ${width}
${prefix}3 vss vss vout1 vout1 ${pmos} ${mir}
.ends gap_gym_fe_20
