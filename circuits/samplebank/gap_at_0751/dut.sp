* Analog Circuits SKY130, analogtobi_0751. See docs/source-audit.md.
.subckt gap_at_0751 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vin1 vclk2 n6 vss ${nmos} ${width}
${prefix}2 vin1 vclk1 n6 vss ${nmos} ${mir}
${prefix}3 vdd n6 vout1 n7 ${nmos} ${mir}
C4 n6 n7 1p
R5 vout1 n7 10k
.ends gap_at_0751
