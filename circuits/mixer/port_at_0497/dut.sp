* Analog Circuits SKY130, analogtobi_0497. See docs/source-audit.md.
.subckt port_at_0497 vclk1 vclk2 vdd vin1 vout1 vout2 vss
${prefix}1 vout1 n8 vss vss ${nmos} ${width}
${prefix}2 vout2 n7 vss vss ${nmos} ${mir}
${prefix}3 n8 vclk1 vin1 vss ${nmos} ${mir}
${prefix}4 n7 vclk2 vin1 vss ${nmos} ${mir}
R5 vdd vout2 10k
R6 vdd vout1 10k
.ends port_at_0497
