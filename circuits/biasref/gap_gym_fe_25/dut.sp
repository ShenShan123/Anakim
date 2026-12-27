* AnalogGym, gym_fe_25. See docs/source-audit.md.
.subckt gap_gym_fe_25 vdd vout1 vss
${prefix}1 vout1 vdd vdd vdd ${pmos} ${width}
${prefix}2 vdd vdd vdd vdd ${pmos} ${mir}
${prefix}3 vss vss vout1 vout1 ${pmos} ${mir}
${prefix}4 vss vdd vdd vdd ${pmos} ${mir}
.ends gap_gym_fe_25
