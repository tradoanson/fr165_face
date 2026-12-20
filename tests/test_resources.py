import unittest
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RES = ROOT / 'resources'

class ResourceTests(unittest.TestCase):
    def test_xml_parse(self):
        for p in [ROOT / 'manifest.xml', *RES.rglob('*.xml')]:
            with self.subTest(file=p.name):
                ET.parse(p)

    def test_settings_defaults(self):
        props = {p.attrib['id']: p.text for p in ET.parse(RES / 'settings/properties.xml').getroot()}
        settings = ET.parse(RES / 'settings/settings.xml').getroot()
        strings = {s.attrib['id'] for s in ET.parse(RES / 'strings/strings.xml').getroot()}
        keys = set()
        for s in settings:
            key = s.attrib['propertyKey'].removeprefix('@Properties.')
            self.assertIn(key, props)
            self.assertNotIn(key, keys)
            keys.add(key)
            self.assertIn(s.attrib['title'].removeprefix('@Strings.'), strings)
            config = s.find('settingConfig')
            if config.attrib['type'] == 'list':
                values = [e.attrib['value'] for e in config]
                self.assertEqual(len(values), len(set(values)))
                self.assertIn(props[key], values)
                for e in config:
                    self.assertIn(e.text.removeprefix('@Strings.'), strings)
        self.assertEqual(keys, set(props))
        self.assertTrue(all('slot'+str(i) in keys for i in range(1,7)))

    def test_device_target(self):
        ns = {'iq': 'http://www.garmin.com/xml/connectiq'}
        app = ET.parse(ROOT / 'manifest.xml').getroot().find('iq:application', ns)
        self.assertEqual(app.attrib['type'], 'watchface')
        self.assertEqual([p.attrib['id'] for p in app.findall('iq:products/iq:product', ns)], ['fr165'])

if __name__ == '__main__':
    unittest.main()
