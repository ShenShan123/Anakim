* Analog Circuits SKY130, analogtobi_0444. See docs/source-audit.md.
.subckt gap_at_0444 ib1 vdd vin1 vin2 vout1 vout2 vss
R1 vdd vout2 10k
R2 vdd vout1 10k
${prefix}3 vout2 vin2 n8 n7 ${nmos} ${width}
${prefix}4 vout1 vin1 n8 n7 ${nmos} ${mir}
${prefix}5 ib1 ib1 n7 n7 ${nmos} ${mir}
${prefix}6 n8 ib1 n7 n7 ${nmos} ${mir}
L7 vss wireL7 1u
RL7 wireL7 n7 1
.ends gap_at_0444
