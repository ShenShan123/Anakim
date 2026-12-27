* AnalogGym, gym_fe_08. See docs/source-audit.md.
.subckt gap_gym_fe_08 vdd vout1 vss
${prefix}1 vss vss vout1 vdd ${pmos} ${width}
${prefix}2 vout1 vdd vdd vdd ${pmos} ${mir}
.ends gap_gym_fe_08
