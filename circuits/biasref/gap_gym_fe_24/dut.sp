* AnalogGym, gym_fe_24. See docs/source-audit.md.
.subckt gap_gym_fe_24 vdd vout1 vss
${prefix}1 vss vss vout1 vdd ${pmos} ${width}
${prefix}2 vss vdd vdd vdd ${pmos} ${mir}
${prefix}3 vout1 vdd vdd vdd ${pmos} ${mir}
${prefix}4 vdd vdd vdd vdd ${pmos} ${mir}
.ends gap_gym_fe_24
