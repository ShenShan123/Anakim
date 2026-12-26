* Adapted from Analog Circuits SKY130. analogtobi_2015, core. See docs/blocks.md.
.subckt blk_at_2015 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin2 n10 n13 ${pmos} ${mir}
${prefix}2 n11 vin1 n10 n13 ${pmos} ${mir}
${prefix}3 n10 n8 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n12 n15 vss ${nmos} ${width}
${prefix}5 n11 n12 n14 vss ${nmos} ${width}
${prefix}6 n15 n11 vss vss ${nmos} ${width}
${prefix}7 n14 n11 vss vss ${nmos} ${width}
${prefix}8 n8 vb1 vss vss ${nmos} ${width}
${prefix}9 vb1 vb1 vss vss ${nmos} ${width}
${prefix}10 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}11 vb1 n9 vdd vdd ${pmos} ${mir}
${prefix}12 n9 vb2 vss vss ${nmos} ${width}
${prefix}13 n7 vb2 vss vss ${nmos} ${width}
${prefix}14 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}15 vb2 n9 vdd vdd ${pmos} ${mir}
R16 vb2 n7 10k
.ends blk_at_2015
