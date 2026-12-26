* Adapted from Analog Circuits SKY130. analogtobi_0953, core. See docs/blocks.md.
.subckt blk_at_0953 ib1 vcm1 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout1 n8 vdd vdd ${pmos} ${mir}
${prefix}2 vout2 n8 vdd vdd ${pmos} ${mir}
${prefix}3 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}4 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}5 ib1 n12 vss vss ${nmos} ${width}
${prefix}6 n9 n12 vss vss ${nmos} ${width}
${prefix}7 n11 n12 vss vss ${nmos} ${width}
${prefix}8 vout1 vin2 n11 vss ${nmos} ${width}
${prefix}9 vout2 vin1 n11 vss ${nmos} ${width}
${prefix}10 n13 n10 n9 vss ${nmos} ${width}
${prefix}11 n8 vcm1 n9 vss ${nmos} ${width}
R12 vout1 n10 10k
R13 vout2 n10 10k
.ends blk_at_0953
