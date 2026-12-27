* Analog Circuits SKY130, analogtobi_0203. See docs/source-audit.md.
.subckt gap_at_0203 vdd vin1 vout1 vss
${prefix}1 vout1 vin1 vdd vdd ${pmos} ${mir}
${prefix}2 vout1 vin1 n4 vss ${nmos} ${width}
R3 n4 vss 10k
R4 vout1 n4 10k
.ends gap_at_0203
