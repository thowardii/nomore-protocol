import { useState, useEffect } from 'react'
import { BrowserRouter as Router, Routes, Route, Navigate } from 'react-router-dom'
import { Button } from '@/components/ui/button.jsx'
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from '@/components/ui/card.jsx'
import { Badge } from '@/components/ui/badge.jsx'
import { Tabs, TabsContent, TabsList, TabsTrigger } from '@/components/ui/tabs.jsx'
import { Progress } from '@/components/ui/progress.jsx'
import { 
  Vote, 
  Users, 
  FileText, 
  TrendingUp, 
  Shield, 
  Zap, 
  Globe, 
  ChevronRight,
  Github,
  Twitter,
  MessageCircle,
  ExternalLink
} from 'lucide-react'
import './App.css'

// Mock data for demonstration
const mockPetitions = [
  {
    id: 1,
    title: "Implement Universal Basic Income",
    description: "A proposal to establish a universal basic income program for all citizens",
    creator: "0x1234...5678",
    signatures: 15420,
    target: 25000,
    deadline: "2024-12-31",
    status: "active"
  },
  {
    id: 2,
    title: "Climate Action Initiative",
    description: "Comprehensive climate action plan with renewable energy targets",
    creator: "0x9876...5432",
    signatures: 8750,
    target: 15000,
    deadline: "2024-11-15",
    status: "active"
  },
  {
    id: 3,
    title: "Digital Privacy Rights",
    description: "Establish fundamental digital privacy rights for all citizens",
    creator: "0x5555...7777",
    signatures: 12300,
    target: 20000,
    deadline: "2024-10-30",
    status: "completed"
  }
]

const mockProposals = [
  {
    id: 1,
    title: "Governance Token Distribution",
    description: "Proposal for fair distribution of governance tokens",
    type: "Simple Voting",
    forVotes: 45600,
    againstVotes: 12400,
    status: "active",
    deadline: "2024-11-20"
  },
  {
    id: 2,
    title: "Platform Fee Structure",
    description: "Adjust platform fees for sustainable operations",
    type: "Quadratic Voting",
    forVotes: 28900,
    againstVotes: 15600,
    status: "active",
    deadline: "2024-11-25"
  }
]

function Header() {
  return (
    <header className="border-b bg-background/95 backdrop-blur supports-[backdrop-filter]:bg-background/60">
      <div className="container mx-auto px-4 py-4">
        <div className="flex items-center justify-between">
          <div className="flex items-center space-x-4">
            <div className="flex items-center space-x-2">
              <Vote className="h-8 w-8 text-primary" />
              <h1 className="text-2xl font-bold">NoMore Protocol</h1>
            </div>
            <Badge variant="secondary" className="hidden sm:inline-flex">
              Decentralized Governance
            </Badge>
          </div>
          
          <nav className="hidden md:flex items-center space-x-6">
            <a href="#petitions" className="text-sm font-medium hover:text-primary transition-colors">
              Petitions
            </a>
            <a href="#proposals" className="text-sm font-medium hover:text-primary transition-colors">
              Proposals
            </a>
            <a href="#coalitions" className="text-sm font-medium hover:text-primary transition-colors">
              Coalitions
            </a>
            <a href="#docs" className="text-sm font-medium hover:text-primary transition-colors">
              Docs
            </a>
          </nav>

          <div className="flex items-center space-x-2">
            <Button variant="outline" size="sm">
              Connect Wallet
            </Button>
            <Button size="sm">
              Create Petition
            </Button>
          </div>
        </div>
      </div>
    </header>
  )
}

function Hero() {
  return (
    <section className="py-20 px-4 text-center bg-gradient-to-b from-background to-muted/20">
      <div className="container mx-auto max-w-4xl">
        <div className="space-y-6">
          <Badge variant="outline" className="text-sm">
            🚀 Now Live on Ethereum Mainnet
          </Badge>
          
          <h1 className="text-4xl md:text-6xl font-bold tracking-tight">
            Become the blockchain{' '}
            <span className="text-primary">petition</span>
          </h1>
          
          <p className="text-xl text-muted-foreground max-w-2xl mx-auto leading-relaxed">
            Decentralized coalition. No more masters, no permission. 
            Code replaces blind submission in the future of democratic governance.
          </p>
          
          <div className="flex flex-col sm:flex-row gap-4 justify-center items-center pt-6">
            <Button size="lg" className="w-full sm:w-auto">
              Start a Petition
              <ChevronRight className="ml-2 h-4 w-4" />
            </Button>
            <Button variant="outline" size="lg" className="w-full sm:w-auto">
              <Github className="mr-2 h-4 w-4" />
              View on GitHub
            </Button>
          </div>
        </div>
      </div>
    </section>
  )
}

function StatsSection() {
  const stats = [
    { label: "Active Petitions", value: "1,247", icon: FileText },
    { label: "Total Signatures", value: "89,432", icon: Users },
    { label: "Proposals Voted", value: "356", icon: Vote },
    { label: "Success Rate", value: "94.2%", icon: TrendingUp }
  ]

  return (
    <section className="py-16 px-4">
      <div className="container mx-auto">
        <div className="grid grid-cols-2 md:grid-cols-4 gap-6">
          {stats.map((stat, index) => (
            <Card key={index} className="text-center">
              <CardContent className="pt-6">
                <stat.icon className="h-8 w-8 mx-auto mb-2 text-primary" />
                <div className="text-2xl font-bold">{stat.value}</div>
                <div className="text-sm text-muted-foreground">{stat.label}</div>
              </CardContent>
            </Card>
          ))}
        </div>
      </div>
    </section>
  )
}

function FeaturesSection() {
  const features = [
    {
      icon: Shield,
      title: "Immutable Records",
      description: "Petitions and votes stored on-chain cannot be censored or manipulated"
    },
    {
      icon: Zap,
      title: "Instant Verification",
      description: "Cryptographic verification ensures transparency and prevents fraud"
    },
    {
      icon: Users,
      title: "Decentralized Coalitions",
      description: "Form and manage DAOs with flexible governance structures"
    },
    {
      icon: Globe,
      title: "Global Accessibility",
      description: "Participate in governance from anywhere without permission"
    }
  ]

  return (
    <section className="py-20 px-4 bg-muted/30">
      <div className="container mx-auto max-w-6xl">
        <div className="text-center mb-16">
          <h2 className="text-3xl md:text-4xl font-bold mb-4">
            Powered by Blockchain Democracy
          </h2>
          <p className="text-xl text-muted-foreground max-w-2xl mx-auto">
            Revolutionary features that ensure your voice is heard and your vote counts
          </p>
        </div>
        
        <div className="grid md:grid-cols-2 lg:grid-cols-4 gap-8">
          {features.map((feature, index) => (
            <Card key={index} className="text-center hover:shadow-lg transition-shadow">
              <CardContent className="pt-6">
                <feature.icon className="h-12 w-12 mx-auto mb-4 text-primary" />
                <h3 className="text-lg font-semibold mb-2">{feature.title}</h3>
                <p className="text-muted-foreground text-sm">{feature.description}</p>
              </CardContent>
            </Card>
          ))}
        </div>
      </div>
    </section>
  )
}

function PetitionsSection() {
  return (
    <section className="py-20 px-4" id="petitions">
      <div className="container mx-auto max-w-6xl">
        <div className="flex items-center justify-between mb-8">
          <div>
            <h2 className="text-3xl font-bold mb-2">Active Petitions</h2>
            <p className="text-muted-foreground">Join the movement for change</p>
          </div>
          <Button variant="outline">
            View All
            <ExternalLink className="ml-2 h-4 w-4" />
          </Button>
        </div>
        
        <div className="grid md:grid-cols-2 lg:grid-cols-3 gap-6">
          {mockPetitions.map((petition) => (
            <Card key={petition.id} className="hover:shadow-lg transition-shadow">
              <CardHeader>
                <div className="flex items-center justify-between">
                  <Badge variant={petition.status === 'active' ? 'default' : 'secondary'}>
                    {petition.status}
                  </Badge>
                  <span className="text-sm text-muted-foreground">
                    {petition.deadline}
                  </span>
                </div>
                <CardTitle className="text-lg">{petition.title}</CardTitle>
                <CardDescription>{petition.description}</CardDescription>
              </CardHeader>
              <CardContent>
                <div className="space-y-4">
                  <div>
                    <div className="flex justify-between text-sm mb-2">
                      <span>{petition.signatures.toLocaleString()} signatures</span>
                      <span>{petition.target.toLocaleString()} target</span>
                    </div>
                    <Progress 
                      value={(petition.signatures / petition.target) * 100} 
                      className="h-2"
                    />
                  </div>
                  
                  <div className="flex items-center justify-between">
                    <span className="text-sm text-muted-foreground">
                      by {petition.creator}
                    </span>
                    <Button size="sm">
                      Sign Petition
                    </Button>
                  </div>
                </div>
              </CardContent>
            </Card>
          ))}
        </div>
      </div>
    </section>
  )
}

function ProposalsSection() {
  return (
    <section className="py-20 px-4 bg-muted/30" id="proposals">
      <div className="container mx-auto max-w-6xl">
        <div className="flex items-center justify-between mb-8">
          <div>
            <h2 className="text-3xl font-bold mb-2">Governance Proposals</h2>
            <p className="text-muted-foreground">Shape the future of the protocol</p>
          </div>
          <Button variant="outline">
            Create Proposal
          </Button>
        </div>
        
        <div className="grid md:grid-cols-2 gap-6">
          {mockProposals.map((proposal) => (
            <Card key={proposal.id} className="hover:shadow-lg transition-shadow">
              <CardHeader>
                <div className="flex items-center justify-between">
                  <Badge variant="outline">{proposal.type}</Badge>
                  <span className="text-sm text-muted-foreground">
                    Ends {proposal.deadline}
                  </span>
                </div>
                <CardTitle className="text-lg">{proposal.title}</CardTitle>
                <CardDescription>{proposal.description}</CardDescription>
              </CardHeader>
              <CardContent>
                <div className="space-y-4">
                  <div className="grid grid-cols-2 gap-4 text-sm">
                    <div className="text-center p-3 bg-green-50 dark:bg-green-950 rounded-lg">
                      <div className="font-semibold text-green-700 dark:text-green-300">
                        {proposal.forVotes.toLocaleString()}
                      </div>
                      <div className="text-green-600 dark:text-green-400">For</div>
                    </div>
                    <div className="text-center p-3 bg-red-50 dark:bg-red-950 rounded-lg">
                      <div className="font-semibold text-red-700 dark:text-red-300">
                        {proposal.againstVotes.toLocaleString()}
                      </div>
                      <div className="text-red-600 dark:text-red-400">Against</div>
                    </div>
                  </div>
                  
                  <div className="flex gap-2">
                    <Button size="sm" className="flex-1">
                      Vote For
                    </Button>
                    <Button size="sm" variant="outline" className="flex-1">
                      Vote Against
                    </Button>
                  </div>
                </div>
              </CardContent>
            </Card>
          ))}
        </div>
      </div>
    </section>
  )
}

function Footer() {
  return (
    <footer className="border-t bg-background py-12">
      <div className="container mx-auto px-4">
        <div className="grid md:grid-cols-4 gap-8">
          <div className="space-y-4">
            <div className="flex items-center space-x-2">
              <Vote className="h-6 w-6 text-primary" />
              <span className="font-bold">NoMore Protocol</span>
            </div>
            <p className="text-sm text-muted-foreground">
              Empowering citizens through decentralized governance and blockchain democracy.
            </p>
            <div className="flex space-x-4">
              <Button variant="ghost" size="sm">
                <Github className="h-4 w-4" />
              </Button>
              <Button variant="ghost" size="sm">
                <Twitter className="h-4 w-4" />
              </Button>
              <Button variant="ghost" size="sm">
                <MessageCircle className="h-4 w-4" />
              </Button>
            </div>
          </div>
          
          <div>
            <h3 className="font-semibold mb-4">Platform</h3>
            <ul className="space-y-2 text-sm text-muted-foreground">
              <li><a href="#" className="hover:text-foreground">Petitions</a></li>
              <li><a href="#" className="hover:text-foreground">Proposals</a></li>
              <li><a href="#" className="hover:text-foreground">Coalitions</a></li>
              <li><a href="#" className="hover:text-foreground">Analytics</a></li>
            </ul>
          </div>
          
          <div>
            <h3 className="font-semibold mb-4">Resources</h3>
            <ul className="space-y-2 text-sm text-muted-foreground">
              <li><a href="#" className="hover:text-foreground">Documentation</a></li>
              <li><a href="#" className="hover:text-foreground">API Reference</a></li>
              <li><a href="#" className="hover:text-foreground">Smart Contracts</a></li>
              <li><a href="#" className="hover:text-foreground">Security</a></li>
            </ul>
          </div>
          
          <div>
            <h3 className="font-semibold mb-4">Community</h3>
            <ul className="space-y-2 text-sm text-muted-foreground">
              <li><a href="#" className="hover:text-foreground">Discord</a></li>
              <li><a href="#" className="hover:text-foreground">Forum</a></li>
              <li><a href="#" className="hover:text-foreground">Blog</a></li>
              <li><a href="#" className="hover:text-foreground">Newsletter</a></li>
            </ul>
          </div>
        </div>
        
        <div className="border-t mt-8 pt-8 text-center text-sm text-muted-foreground">
          <p>&copy; 2024 NoMore Protocol. Built with ❤️ for a more democratic future.</p>
        </div>
      </div>
    </footer>
  )
}

function App() {
  return (
    <Router>
      <div className="min-h-screen bg-background">
        <Header />
        <main>
          <Hero />
          <StatsSection />
          <FeaturesSection />
          <PetitionsSection />
          <ProposalsSection />
        </main>
        <Footer />
      </div>
    </Router>
  )
}

export default App
