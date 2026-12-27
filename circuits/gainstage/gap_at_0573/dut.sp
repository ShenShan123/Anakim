* Analog Circuits SKY130, analogtobi_0573. See docs/source-audit.md.
.subckt gap_at_0573 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout1 vout2 n6 vss ${nmos} ${width}
${prefix}2 vout2 vout1 n6 vss ${nmos} ${mir}
${prefix}3 vout2 vout2 n7 vss ${nmos} ${mir}
${prefix}4 vout1 vout1 n7 vss ${nmos} ${mir}
${prefix}5 n7 vin2 vss vss ${nmos} ${mir}
${prefix}6 n6 vin1 vss vss ${nmos} ${mir}
L7 vdd wireL7 1u
RL7 wireL7 vout2 1
L8 vdd wireL8 1u
RL8 wireL8 vout1 1
.ends gap_at_0573
