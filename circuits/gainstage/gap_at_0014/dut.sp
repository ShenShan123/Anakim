* Analog Circuits SKY130, analogtobi_0014. See docs/source-audit.md.
.subckt gap_at_0014 vdd vin1 vout1 vss
${prefix}1 vout1 vin1 n4 vss ${nmos} ${width}
${prefix}2 vss vss n4 vdd ${pmos} ${mir}
R3 vdd vout1 10k
.ends gap_at_0014
