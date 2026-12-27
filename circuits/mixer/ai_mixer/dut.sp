* Adapted from AICircuit. See docs/source-audit.md.
.subckt ai_mixer ip im a b op om vdd vss
${prefix}mn5 mnet2 im mnet3 vss ${nmos} ${width} M=4
${prefix}mn4 mnet1 ip mnet3 vss ${nmos} ${width} M=4
${prefix}mn3 om a mnet2 vss ${nmos} ${mir} M=4
${prefix}mn2 op b mnet2 vss ${nmos} ${mir} M=4
${prefix}mn1 om b mnet1 vss ${nmos} ${mir} M=4
${prefix}mn0 op a mnet1 vss ${nmos} ${mir} M=4
Rm1 vdd om 5k
Rm0 vdd op 5k
Cm1 vdd om 100f
Cm0 vdd op 100f
Gmi14 mnet3 vss cur='vb*20u'
.ends ai_mixer
