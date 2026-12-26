* Adapted from Analog Circuits SKY130. analogtobi_1786, core. See docs/blocks.md.
.subckt blk_at_1786 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 n14 n11 vss vss ${nmos} ${width}
${prefix}2 n12 n11 vss vss ${nmos} ${width}
${prefix}3 n11 n9 n14 vss ${nmos} ${width}
${prefix}4 vout1 n9 n12 vss ${nmos} ${width}
${prefix}5 n15 vin1 n7 vss ${nmos} ${width}
${prefix}6 n13 vin2 n7 vss ${nmos} ${width}
${prefix}7 n7 n8 vss vss ${nmos} ${width}
${prefix}8 n11 vb2 n13 vdd ${pmos} ${mir}
${prefix}9 vout1 vb2 n15 vdd ${pmos} ${mir}
${prefix}10 n15 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n13 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n9 n9 n8 vss ${nmos} ${width}
${prefix}13 n8 n8 vss vss ${nmos} ${width}
${prefix}14 n9 n10 vdd vdd ${pmos} ${mir}
R15 vdd n16 10k
R16 n10 vss 10k
${prefix}17 n10 n10 n16 vdd ${pmos} ${mir}
.ends blk_at_1786
