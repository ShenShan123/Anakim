* Analog Circuits SKY130, analogtobi_0774. See docs/source-audit.md.
.subckt gap_at_0774 iout2 vdd vin1 vin2 vout1 vss
${prefix}1 vdd vin2 n6 vss ${nmos} ${width}
${prefix}2 iout2 vin2 n7 vss ${nmos} ${mir}
${prefix}3 vdd vin1 n7 vss ${nmos} ${mir}
${prefix}4 vout1 vin1 n6 vss ${nmos} ${mir}
.ends gap_at_0774
