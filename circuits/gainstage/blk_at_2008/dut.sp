* Adapted from Analog Circuits SKY130. analogtobi_2008, core. See docs/blocks.md.
.subckt blk_at_2008 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin2 n8 n12 ${pmos} ${mir}
${prefix}2 n10 vin1 n8 n12 ${pmos} ${mir}
${prefix}3 n8 n6 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n11 n14 vss ${nmos} ${width}
${prefix}5 n10 n11 n13 vss ${nmos} ${width}
${prefix}6 n14 n10 vss vss ${nmos} ${width}
${prefix}7 n13 n10 vss vss ${nmos} ${width}
${prefix}8 n6 n7 vss vss ${nmos} ${width}
${prefix}9 n6 n6 vdd vdd ${pmos} ${mir}
R10 n7 vss 10k
${prefix}11 vb1 n9 n7 vss ${nmos} ${width}
${prefix}12 n9 n7 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n9 vb1 vdd vdd ${pmos} ${mir}
.ends blk_at_2008
