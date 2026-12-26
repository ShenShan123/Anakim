* Adapted from Analog Circuits SKY130. analogtobi_2001, core. See docs/blocks.md.
.subckt blk_at_2001 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin2 n8 n11 ${pmos} ${mir}
${prefix}2 n9 vin1 n8 n11 ${pmos} ${mir}
${prefix}3 n8 n6 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n10 n13 vss ${nmos} ${width}
${prefix}5 n9 n10 n12 vss ${nmos} ${width}
${prefix}6 n13 n9 vss vss ${nmos} ${width}
${prefix}7 n12 n9 vss vss ${nmos} ${width}
${prefix}8 n6 vb1 vss vss ${nmos} ${width}
${prefix}9 vb1 vb1 vss vss ${nmos} ${width}
${prefix}10 n15 n7 vss vss ${nmos} ${width}
${prefix}11 n6 n6 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 n15 vdd vdd ${pmos} ${mir}
${prefix}13 n15 n15 vdd vdd ${pmos} ${mir}
R14 n7 n14 10k
R15 vdd n14 10k
R16 vdd n7 10k
${prefix}17 n14 n7 vss vss ${nmos} ${width}
${prefix}18 n7 n7 vss vss ${nmos} ${width}
.ends blk_at_2001
