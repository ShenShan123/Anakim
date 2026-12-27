* Analog Circuits SKY130, analogtobi_0571. See docs/source-audit.md.
.subckt gap_at_0571 vdd vin1 vin2 vout1 vout2 vss
R1 vdd vout1 10k
R2 vdd vout2 10k
${prefix}3 vout1 vout2 n6 vss ${nmos} ${width}
${prefix}4 vout2 vout1 n6 vss ${nmos} ${mir}
${prefix}5 vout2 vout2 n7 vss ${nmos} ${mir}
${prefix}6 vout1 vout1 n7 vss ${nmos} ${mir}
${prefix}7 vout1 vin2 vss vss ${nmos} ${mir}
${prefix}8 n6 vin1 vss vss ${nmos} ${mir}
.ends gap_at_0571
