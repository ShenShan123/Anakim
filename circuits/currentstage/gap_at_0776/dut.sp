* Analog Circuits SKY130, analogtobi_0776. See docs/source-audit.md.
.subckt gap_at_0776 ib1 iout2 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n9 ib1 vss ${nmos} ${width}
${prefix}2 iout2 vin2 ib1 vss ${nmos} ${mir}
${prefix}3 n9 vb1 vss vss ${nmos} ${mir}
${prefix}4 vdd vin2 n9 vss ${nmos} ${mir}
${prefix}5 n8 vb1 vss vss ${nmos} ${mir}
${prefix}6 iout2 n8 ib1 vss ${nmos} ${mir}
${prefix}7 vout1 vin1 ib1 vss ${nmos} ${mir}
${prefix}8 vdd vin1 n8 vss ${nmos} ${mir}
.ends gap_at_0776
