* Adapted from Analog Circuits SKY130. analogtobi_1958, core. See docs/blocks.md.
.subckt blk_at_1958 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin1 n10 vss ${nmos} ${width}
${prefix}2 n9 vin2 n10 vss ${nmos} ${width}
${prefix}3 n10 n7 vss vss ${nmos} ${width}
${prefix}4 n9 n11 n12 vdd ${pmos} ${mir}
${prefix}5 vout1 n11 n13 vdd ${pmos} ${mir}
${prefix}6 n13 n9 vdd vdd ${pmos} ${mir}
${prefix}7 n12 n9 vdd vdd ${pmos} ${mir}
${prefix}8 vb1 n7 vss vss ${nmos} ${width}
${prefix}9 n7 n7 vss vss ${nmos} ${width}
${prefix}10 n14 n8 vss vss ${nmos} ${width}
${prefix}11 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n7 n14 vdd vdd ${pmos} ${mir}
${prefix}13 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}14 n8 n8 vss vss ${nmos} ${width}
${prefix}15 n6 n8 vss vss ${nmos} ${width}
${prefix}16 n8 n6 vdd vdd ${pmos} ${mir}
R17 vdd n8 10k
R18 vdd n6 10k
.ends blk_at_1958
