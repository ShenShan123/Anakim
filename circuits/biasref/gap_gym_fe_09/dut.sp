* AnalogGym, gym_fe_09. See docs/source-audit.md.
.subckt gap_gym_fe_09 vdd vout1 vss
${prefix}1 vss vss vout1 vout1 ${pmos} ${width}
${prefix}2 vout1 vdd vdd vdd ${pmos} ${mir}
.ends gap_gym_fe_09
