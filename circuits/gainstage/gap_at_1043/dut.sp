* Analog Circuits SKY130, analogtobi_1043. See docs/source-audit.md.
.subckt gap_at_1043 vdd vin1 vin2 vin3 vin4 vin5 vout1 vout2 vss
${prefix}1 vout2 vin5 n12 vss ${nmos} ${width}
${prefix}2 vout1 vin1 n12 vss ${nmos} ${mir}
${prefix}3 vout1 vin4 n11 vss ${nmos} ${mir}
${prefix}4 vout2 vin1 n11 vss ${nmos} ${mir}
${prefix}5 vout1 vin3 n10 vss ${nmos} ${mir}
${prefix}6 vout2 vin1 n10 vss ${nmos} ${mir}
${prefix}7 vout1 vin2 n9 vss ${nmos} ${mir}
${prefix}8 vout2 vin1 n9 vss ${nmos} ${mir}
R9 n12 vss 10k
R10 n11 vss 10k
R11 n10 vss 10k
R12 n9 vss 10k
R13 vdd vout1 10k
R14 vdd vout2 10k
.ends gap_at_1043
