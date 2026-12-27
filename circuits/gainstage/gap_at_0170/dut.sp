* Analog Circuits SKY130, analogtobi_0170. See docs/source-audit.md.
.subckt gap_at_0170 ib1 vdd vin1 vout1 vss
${prefix}1 vdd vout1 ib1 vss ${nmos} ${width}
${prefix}2 vout1 ib1 vss vss ${nmos} ${mir}
R3 vdd vout1 10k
R4 vin1 ib1 10k
.ends gap_at_0170
