* Analog Circuits SKY130, analogtobi_0769. See docs/source-audit.md.
.subckt gap_at_0769 ib1 ib2 iout2 vcont1 vdd vin1 vin2 vout1 vss
${prefix}1 n10 vcont1 n9 vss ${nmos} ${width}
${prefix}2 iout2 ib2 vss vss ${nmos} ${mir}
${prefix}3 vout1 ib2 vss vss ${nmos} ${mir}
${prefix}4 n10 ib2 vss vss ${nmos} ${mir}
${prefix}5 n9 ib2 vss vss ${nmos} ${mir}
${prefix}6 ib1 vin2 n10 vss ${nmos} ${mir}
${prefix}7 ib1 vin1 n9 vss ${nmos} ${mir}
${prefix}8 vdd ib1 ib2 vss ${nmos} ${mir}
${prefix}9 vdd ib1 ib2 vss ${nmos} ${mir}
.ends gap_at_0769
