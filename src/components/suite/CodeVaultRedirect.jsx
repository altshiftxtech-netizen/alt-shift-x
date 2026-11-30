import { useEffect } from 'react';
import { useLocation } from 'react-router-dom';
import suiteBentoNodes from '@/components/suite/suiteBentoNodes';

const origin = suiteBentoNodes.find(node => node.id === 'codevault').url;

export default function CodeVaultRedirect() {
  const { search, hash } = useLocation();
  const destination = `${origin}/${search}${hash}`;
  useEffect(() => { window.location.replace(destination); }, [destination]);
  return <a href={destination}>Open CodeVault</a>;
}