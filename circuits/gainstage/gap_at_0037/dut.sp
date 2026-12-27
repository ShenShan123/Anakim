* Analog Circuits SKY130, analogtobi_0037. See docs/source-audit.md.
.subckt gap_at_0037 vb1 vdd vin1 vout1 vss
R1 vdd vout1 10k
${prefix}2 n5 vin1 vss vss ${nmos} ${width}
${prefix}3 vout1 vb1 n5 vss ${nmos} ${mir}
.ends gap_at_0037
