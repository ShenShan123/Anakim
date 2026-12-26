* Adapted from Analog Circuits SKY130. analogtobi_1048, core. See docs/blocks.md.
.subckt blk_at_1048 ib1 vb1 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}2 n13 ib1 vdd vdd ${pmos} ${mir}
${prefix}3 n14 ib1 vdd vdd ${pmos} ${mir}
${prefix}4 ib1 ib1 vdd vdd ${pmos} ${mir}
${prefix}5 n11 vb1 vss vss ${nmos} ${width}
${prefix}6 vout2 n13 n11 vss ${nmos} ${width}
${prefix}7 vout1 n14 n11 vss ${nmos} ${width}
${prefix}8 n10 n8 vss vss ${nmos} ${width}
${prefix}9 n10 n9 vss vss ${nmos} ${width}
${prefix}10 n13 vin2 n10 vss ${nmos} ${width}
${prefix}11 n14 vin1 n10 vss ${nmos} ${width}
${prefix}12 n14 n14 n13 vss ${nmos} ${width}
${prefix}13 n13 n13 n14 vss ${nmos} ${width}
${prefix}14 n9 n9 vss vss ${nmos} ${width}
${prefix}15 n8 n8 vss vss ${nmos} ${width}
${prefix}16 n15 vdd n9 vss ${nmos} ${width}
${prefix}17 n16 vdd n8 vss ${nmos} ${width}
${prefix}18 vdd n14 n15 vss ${nmos} ${width}
${prefix}19 vdd n13 n16 vss ${nmos} ${width}
R20 n12 vout2 10k
R21 n12 vout1 10k
.ends blk_at_1048
