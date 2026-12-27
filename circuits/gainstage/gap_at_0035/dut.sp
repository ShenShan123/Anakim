* Analog Circuits SKY130, analogtobi_0035. See docs/source-audit.md.
.subckt gap_at_0035 vb1 vdd vin1 vout1 vss
R1 vdd vout1 10k
${prefix}2 n5 vb1 vss vss ${nmos} ${width}
${prefix}3 vout1 vin1 n5 vss ${nmos} ${mir}
.ends gap_at_0035
